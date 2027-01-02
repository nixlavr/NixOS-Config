// Colors AnyDesk, which has no dark theme on Linux. It is a GTK 3 program, so most of it
// takes theme.css, added here after the program's own styles. The rest it paints itself in
// fixed grays and sets in the text of labels; those are replaced on the way to cairo and GTK.
// AnyDesk needs this library in place of the functions below, see default.nix.
#define _GNU_SOURCE
#include <dlfcn.h>
#include <gtk/gtk.h>
#include <link.h>
#include <string.h>

#include "colors.h" // BASE00 ... BASE0F, "#rrggbb"

#define NEXT(name) ((__typeof__(&name))dlsym(RTLD_NEXT, #name))

static uintptr_t program_start, program_end;

static int find_program(struct dl_phdr_info *info, size_t size, void *data) {
  for (int i = 0; i < info->dlpi_phnum; i++) {
    const ElfW(Phdr) *part = &info->dlpi_phdr[i];

    if (part->p_type == PT_LOAD && (part->p_flags & PF_X)) {
      program_start = info->dlpi_addr + part->p_vaddr;
      program_end = program_start + part->p_memsz;
    }
  }

  return 1; // the program is the first in the list
}

// GTK paints through the same functions, and its colors are right already.
static gboolean from_program(void *caller) {
  if (program_end == 0) {
    dl_iterate_phdr(find_program, NULL);
  }

  return (uintptr_t)caller >= program_start && (uintptr_t)caller < program_end;
}

// The palette color for one that AnyDesk paints with, or NULL to leave it.
static const char *replacement(double r, double g, double b) {
  double highest = MAX(r, MAX(g, b)), lowest = MIN(r, MIN(g, b));

  if (highest - lowest > 0.1) {
    return r == highest ? BASE08 : b == highest ? BASE0D : NULL;
  }

  return lowest > 0.98 ? BASE01    // fields, cards and menus
         : lowest > 0.92 ? BASE00  // the window
         : lowest > 0.6 ? BASE02   // borders and what is under the pointer
                        : NULL;
}

static void recolor(void *caller, double *r, double *g, double *b) {
  const char *name = from_program(caller) ? replacement(*r, *g, *b) : NULL;
  GdkRGBA color, window;

  if (name == NULL || !gdk_rgba_parse(&color, name) || !gdk_rgba_parse(&window, BASE00)) {
    return;
  }

  // Red and blue lie under text, which is as light or dark as on the window: only tint it.
  double share = strcmp(name, BASE08) == 0 || strcmp(name, BASE0D) == 0 ? 0.35 : 1;

  *r = color.red * share + window.red * (1 - share);
  *g = color.green * share + window.green * (1 - share);
  *b = color.blue * share + window.blue * (1 - share);
}

void cairo_set_source_rgb(cairo_t *cr, double r, double g, double b) {
  recolor(__builtin_return_address(0), &r, &g, &b);
  NEXT(cairo_set_source_rgb)(cr, r, g, b);
}

void cairo_set_source_rgba(cairo_t *cr, double r, double g, double b, double a) {
  recolor(__builtin_return_address(0), &r, &g, &b);
  NEXT(cairo_set_source_rgba)(cr, r, g, b, a);
}

void gdk_cairo_set_source_rgba(cairo_t *cr, const GdkRGBA *rgba) {
  GdkRGBA color = *rgba;

  recolor(__builtin_return_address(0), &color.red, &color.green, &color.blue);
  NEXT(gdk_cairo_set_source_rgba)(cr, &color);
}

// The palette color for one of a text. Red and yellow are warnings and stay apart.
static const char *text_color(const char *name) {
  char **parts = g_strsplit(name, " ", -1); // "rgba (1,2,3,1.00)"
  char *spaceless = g_strjoinv("", parts);
  GdkRGBA color;
  gboolean known = gdk_rgba_parse(&color, spaceless);

  g_free(spaceless);
  g_strfreev(parts);

  if (!known) {
    return NULL;
  }

  double highest = MAX(color.red, MAX(color.green, color.blue));
  double lowest = MIN(color.red, MIN(color.green, color.blue));

  if (highest - lowest > 0.1) {
    return color.red < highest ? BASE0D : color.green > 0.6 ? BASE0A : BASE08;
  }

  return highest > 0.3 && highest < 0.9 ? BASE04 : BASE05;
}

// Replaces the second group of a match, a color, and keeps the first.
static gboolean replace_color(const GMatchInfo *match, GString *result, gpointer is_link) {
  char *before = g_match_info_fetch(match, 1), *name = g_match_info_fetch(match, 2);
  const char *color = is_link ? BASE0D : text_color(name);

  g_string_append(result, before);
  g_string_append(result, color != NULL ? color : name);
  g_free(before);
  g_free(name);

  return FALSE;
}

static char *replace_colors(GRegex **regex, const char *pattern, const char *text, gboolean is_link) {
  if (*regex == NULL) {
    *regex = g_regex_new(pattern, 0, 0, NULL);
  }

  return *regex == NULL ? NULL
                        : g_regex_replace_eval(*regex, text, -1, 0, 0, replace_color,
                                               GINT_TO_POINTER(is_link), NULL);
}

void gtk_label_set_markup(GtkLabel *label, const char *markup) {
  static GRegex *regex;
  char *recolored = markup == NULL ? NULL
                                   : replace_colors(&regex, "(foreground=[\"'])([^\"']*)", markup,
                                                    strstr(markup, "<u>") != NULL);

  NEXT(gtk_label_set_markup)(label, recolored != NULL ? recolored : markup);
  g_free(recolored);
}

// AnyDesk gives each label its own style, "label {color: #000000; ...}".
gboolean gtk_css_provider_load_from_data(GtkCssProvider *provider, const char *data, gssize length,
                                         GError **error) {
  static GRegex *regex;
  char *text = length < 0 ? g_strdup(data) : g_strndup(data, length), *recolored = NULL;

  if (g_str_has_prefix(text, "label")) {
    recolored = replace_colors(&regex,
                               "((?<![-\\w])color: *(?:alpha\\()?)"
                               "(#[0-9A-Fa-f]+|rgba? *\\([^)]*\\)|black|white|gray)",
                               text, FALSE);
  }

  gboolean loaded = NEXT(gtk_css_provider_load_from_data)(
      provider, recolored != NULL ? recolored : text, -1, error);

  g_free(recolored);
  g_free(text);

  return loaded;
}

void gtk_init(int *argc, char ***argv) {
  NEXT(gtk_init)(argc, argv);

  GdkScreen *screen = gdk_screen_get_default();

  if (screen != NULL) {
    GtkCssProvider *css = gtk_css_provider_new();

    gtk_css_provider_load_from_path(css, THEME_CSS, NULL);
    gtk_style_context_add_provider_for_screen(screen, GTK_STYLE_PROVIDER(css),
                                              GTK_STYLE_PROVIDER_PRIORITY_USER + 1);
    g_object_unref(css);
  }
}
