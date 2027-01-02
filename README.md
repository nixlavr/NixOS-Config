<div align="center">
  <img src="docs/nixos.svg" alt="Логотип NixOS" width="140">
  <h1>NixOS Config</h1>
  <p>Конфигурация NixOS и Home Manager для ThinkPad E14 Gen 5:<br>композитор Umbriel, оболочка Noctalia и единая тема через Stylix.</p>
</div>

![Рабочий стол: Umbriel, Noctalia, терминал kitty с fastfetch](docs/screenshot.webp)

## Что внутри

| | |
|---|---|
| Композитор | [Umbriel](https://github.com/noctalia-dev/umbriel), запасные варианты: Niri и KDE Plasma 6 |
| Оболочка | [Noctalia](https://github.com/noctalia-dev/noctalia) |
| Экран входа | Noctalia Greeter, вход по паролю или отпечатку |
| Тема | [Stylix](https://github.com/nix-community/stylix), палитра [Firewatch](https://tintdex.afengim.com/en/schemes/firewatch), иконки Flat Remix |
| Терминал | kitty, zsh с oh-my-zsh, fzf и fzf-tab |
| Запуск программ | rofi |
| Файлы | [Luciole](https://github.com/noctalia-dev/luciole), архивы в Ark |
| Редакторы | Neovim, VS Code |
| Ядро | [CachyOS](https://github.com/xddxdd/nix-cachyos-kernel) |
| Виртуализация | Docker, QEMU с vm-curator |
| 1С | платформа 8.3 и инструменты из [1C-NixOS-DevKit](https://github.com/NixLavr/1C-NixOS-DevKit) |

## Структура

```
flake.nix               # входы и список хостов
lib/                    # mkHost, mkHome и автоимпорт модулей
hosts/                  # umbriel, niri, plasma; thinkpad — общее железо
profiles/               # наборы модулей для системы и Home Manager
modules/nixos/          # системные модули: core, hardware, desktop, packages, services
modules/home-manager/   # пользовательские модули: desktop, programs, theme
modules/shared/         # общие модули: опции темы
overlays/               # изменения пакетов из nixpkgs
pkgs/                   # пакеты, которых нет в nixpkgs
theme/                  # выбор темы: схема, значки, курсор, шрифты
home/                   # настройки пользователя, dotfiles и картинки
```

## Модули

Каждый модуль выключен, пока его не включит профиль или хост. Системные модули настраиваются через `mySystem`, пользовательские через `myHome`.

```nix
# hosts/umbriel/default.nix
mySystem = {
  desktop.umbriel.enable = true;
  fingerprint.enable = true;
  packages.games.enable = false; # включено в профиле workstation
};
```

Новый файл `.nix` в `modules/` подключается сам. Его нужно добавить в git, иначе flake его не увидит.

## Тема

Вид системы и программ задаётся в [theme/default.nix](theme/default.nix):

```nix
myTheme = {
  scheme = "firewatch";       # файл из theme/schemes или схема из пакета base16-schemes
  icons = "flat-remix-blue";  # набор из theme/icons.nix
};
```

Там же фон, курсор и шрифты. Для светлой схемы поставьте ещё `stylix.polarity = "light"`. После изменений нужны и `nw`, и `hw`.

У каждой программы есть свой переключатель `stylix.enable`. По умолчанию он равен общему, поэтому можно отключить цвета одной программе или, наоборот, оставить их только ей:

```nix
# home/default.nix
myHome.programs.kitty.stylix.enable = false;   # одна программа
myHome.theme.stylix.enable = false;            # все сразу

# hosts/<хост>/default.nix
mySystem.boot.stylix.enable = false;              # меню GRUB
mySystem.desktop.greeter.stylix.enable = false;   # экран входа
mySystem.theme.enable = false;                    # и то и другое
```

Firefox получает вместе с системой расширение Dark Reader, а его цвета обновляет Home Manager. Они видны после перезапуска Firefox.

Перед `hw` закройте Vesktop: Home Manager включает тему в его файле настроек. Плагины и остальное там не меняются.

GTK и Qt раскрашиваются целиком: `myHome.theme.gtk.enable` и `myHome.theme.qt.enable`.

## Установка

> [!IMPORTANT]
> Конфигурация рассчитана на конкретный ноутбук. На другом компьютере сначала замените то, что перечислено ниже.

1. Склонируйте репозиторий:

   ```bash
   git clone https://github.com/nixlavr/NixOS-Config.git ~/.system
   ```

2. Запишите конфигурацию своего железа:

   ```bash
   nixos-generate-config --show-hardware-config > ~/.system/hosts/thinkpad/hardware-configuration.nix
   ```

3. Поменяйте под себя:
   - имя пользователя: `mySystem.user.name` на хосте, `username` и `homeDirectory` в `home/default.nix`, имя `lavr` в `homeConfigurations` в `flake.nix`;
   - имя и почту git: `modules/home-manager/programs/git.nix`;
   - папку профиля Firefox: `modules/home-manager/programs/firefox.nix`;
   - мониторы: `home/dotfiles/umbriel/config.toml` и `modules/nixos/desktop/greeter.nix`;
   - датчик отпечатков: драйвер только для Goodix `27c6:550a`, для другого поставьте `mySystem.fingerprint.enable = false`.

4. Добавьте в хранилище Nix дистрибутив 1С с releases.1c.ru или поставьте на хосте `mySystem.onec.enable = false`:

   ```bash
   nix store add-file --name server64_8_3_27_2130.zip /путь/к/архиву
   ```

5. Соберите систему, перезайдите и примените Home Manager:

   ```bash
   sudo nixos-rebuild switch --flake ~/.system#umbriel \
     --option extra-substituters https://cache.lantian.pub/lantian \
     --option extra-trusted-public-keys lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=
   ```

   ```bash
   home-manager switch -b pre-dotfiles --flake ~/.system#lavr
   ```

Дальше хватает алиасов:

| Команда | Что делает |
|---|---|
| `nw` | пересобирает систему для текущего хоста |
| `hw` | применяет Home Manager |

## Клавиши в Umbriel

| Сочетание | Действие |
|---|---|
| `Mod+Shift+/` | список всех сочетаний |
| `Mod+Return` | терминал |
| `Mod+D` | запуск программ |
| `Mod+E` | файлы |
| `Mod+O` | обзор рабочих столов |
| `Mod+Q` | закрыть окно |
| `Mod+F` / `Mod+Shift+F` | развернуть / на весь экран |
| `Mod+V` | плавающий режим для окна |
| `Mod+G` | плавающий режим для всего рабочего стола |
| `Mod+Shift+G` | разложить плавающие окна как в Master |
| `Mod+P` | раскладка Master и обратно |
| `Mod+1`…`Mod+9` | перейти на рабочий стол |
| `Mod+L` | заблокировать экран |
| `Print` | снимок области |

Все сочетания заданы в [home/dotfiles/umbriel/config.toml](home/dotfiles/umbriel/config.toml).

---

<sub>Логотип NixOS взят из пакета <a href="https://github.com/NixOS/nixos-artwork">nixos-artwork</a>.</sub>
