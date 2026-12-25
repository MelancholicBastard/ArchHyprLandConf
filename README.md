# ArchHyprLandConf

Моя конфигурация Arch Linux и Hyprland. Инструкция рассчитана на уже установленный Arch Linux с работающим интернетом и пользователем с доступом к sudo. Конфигурация собирается поэтапно; за основу организации взят [RoyHyprland](https://github.com/itRoy-pentest/RoyHyprland).

## 1. Обновление системы и инструменты сборки

```bash
sudo pacman -Syu
sudo pacman -S --needed base-devel git
```

`base-devel` содержит инструменты для сборки пакетов AUR, `git` нужен для загрузки репозиториев.

## 2. Установка yay

Сборку выполняем от обычного пользователя, не от root. Перед сборкой ознакомьтесь с PKGBUILD: пакеты AUR поддерживаются сообществом.

```bash
git clone https://aur.archlinux.org/yay.git
cd yay
less PKGBUILD
makepkg -si
cd ..
yay --version
```

Если каталог `yay` уже существует, используйте другой рабочий каталог или обновите существующий клон. При установке будет запрошен пароль sudo.

## 3. Базовые пакеты рабочего окружения

Список основан на установленных у меня пакетах. Установка Hyprland и программ не переносит их настройки: конфигурации будут добавляться отдельно.

```bash
sudo pacman -S --needed hyprland uwsm kitty waybar wofi \
  hyprlock hyprpaper hyprshot dunst \
  networkmanager network-manager-applet \
  pipewire pipewire-alsa pipewire-pulse wireplumber \
  xdg-desktop-portal-hyprland polkit-kde-agent \
  dolphin ark 7zip feh grim slurp \
  nwg-look kvantum qt5ct qt6ct qt5-wayland qt6-wayland \
  papirus-icon-theme ttf-jetbrains-mono ttf-jetbrains-mono-nerd \
  noto-fonts noto-fonts-emoji woff2-font-awesome \
  zsh neovim fastfetch
```

- Hyprland — оконное окружение; Waybar и Wofi — панель и меню.
- Kitty — терминал; Hyprlock, Hyprpaper и Hyprshot отвечают за блокировку, обои и снимки экрана.
- nwg-look настраивает GTK, а Kvantum и qt5ct/qt6ct — оформление Qt.
- NetworkManager управляет сетью, PipeWire и WirePlumber — звуком.

Для сети включите службу, если она ещё не включена:

```bash
sudo systemctl enable --now NetworkManager
```

Дополнительно из AUR, согласно моему списку пакетов:

```bash
yay -S --needed wlogout pwvucontrol
```

`wlogout` — меню выхода, `pwvucontrol` — управление звуком. Другие приложения и настройки будут добавляться по разделам. Драйверы видеокарты и загрузчик подбираются под конкретный компьютер.

## 4. Оформление Nord

[Nord](https://github.com/nordtheme/nord) — цветовая палитра; для разных приложений нужны отдельные темы. Для GTK здесь используется [Nordic](https://github.com/EliverLara/Nordic), созданная на основе Nord. Установите тему для текущего пользователя:

```bash
mkdir -p ~/.themes
git clone https://github.com/EliverLara/Nordic.git ~/.themes/Nordic
nwg-look
```

Во вкладке выбора GTK-темы выберите **Nordic** и примените изменения. Перезапустите приложения. Этот способ устанавливает основную тему из репозитория; дополнительные варианты Nordic могут распространяться отдельно в релизах проекта.

Для Qt запустите `kvantummanager`, установите и выберите совместимую тему Kvantum, затем выберите стиль Kvantum в `qt5ct` и `qt6ct`. GTK-тема Nordic сама по себе не устанавливает тему Kvantum. Точные файлы используемого варианта Kvantum будут добавлены после их сверки с текущей системой.

## 5. Тема Nord в Kitty

Откройте Kitty и запустите встроенный выбор темы:

```bash
kitten themes
```

Найдите **Nord**, выберите её и подтвердите изменение конфигурации. Kitty создаст файл темы и подключит его в `~/.config/kitty/kitty.conf`. При наличии своей конфигурации сначала сохраните её копию:

```bash
cp -n ~/.config/kitty/kitty.conf ~/.config/kitty/kitty.conf.bak
```

Команда копирования нужна, только если файл уже существует. Перезапустите Kitty или перезагрузите его конфигурацию сочетанием `Ctrl+Shift+F5`. Собственный конфиг Kitty и остальные настройки будут добавляться в отдельные папки по мере подготовки.

## Дальнейшая настройка

Отдельно будут оформлены конфигурации Hyprland, Waybar, Wofi, Kitty и других программ. Перед копированием конфигураций на действующую систему сохраняйте резервные копии существующих файлов.

## Сбор списка установленных приложений

Скрипт `scripts/collect-app-inventory.sh` только читает сведения о пакетах и приложениях и сохраняет их в локальный каталог `inventory/installed-apps-<дата>/`. Он не устанавливает, не удаляет и не обновляет пакеты.

Из корня клонированного репозитория запустите:

```bash
bash scripts/collect-app-inventory.sh
```

В каталоге отчета появятся:

- `pacman-explicit-repo.txt` — явно установленные пакеты из репозиториев Arch;
- `pacman-explicit-foreign.txt` — явно установленные пакеты из AUR или других источников;
- `pacman-all-with-versions.txt` — все установленные пакеты с версиями;
- `pacman-foreign-with-versions.txt` — сторонние пакеты с версиями;
- `flatpak-apps.txt` — приложения Flatpak, если Flatpak установлен;
- `desktop-launchers.txt` — имена доступных ярлыков приложений.

Проверьте результаты перед добавлением в Git: репозиторий публичный. Полный список пакетов может содержать системные утилиты, библиотеки и инструменты, а не только графические приложения.
