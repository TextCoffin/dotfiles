#!/bin/sh
cd ~ || exit 1

m_a_t() {
    if [ -z "$1" ] || [ -z "$2" ]; then
        echo "Error: Missing arguments."
        echo "Usage: move_and_timestamp <source_folder> <target_directory>"
    else
        local src="${1%/}"
        local dest="${2%/}"

        if [ ! -e "$src" ]; then
            echo "Error: Source folder '$src' does not exist."
        else
            local folder_name=$(basename "$src")
            local new_name="${folder_name}_$(date +%d.%m.%y_%Hhour)"

            # Try to create the directory and check if it succeeded
            if mkdir -p "$dest" 2>/dev/null; then
                # Try to move the folder and check the exit status of 'mv'
                if mv "$src" "$dest/$new_name" 2>/dev/null; then
                    echo "Success: Moved to $dest/$new_name"
                else
                    echo "Error: Failed to move '$src' to '$dest/$new_name'."
                fi
            else
                echo "Error: Cannot create directory '$dest'. Permission denied."
            fi
        fi
    fi
}

apps=("btop" "cava" "fastfetch" "fish" "foot" "picom" "rofi")

for prog in "${apps[@]}"; do
	if command -v "$prog" >/dev/null 2>&1; then
		declare "$prog=1"
	else
		declare "$prog=0"
	fi
done

if [ -d "$HOME/vxwm" ] || command -v vxwm >/dev/null 2>&1; then
	vxwm=1
else
	vxwm=0
fi

install_cfg() {
		local app="$1"
	if [ "${!app:-0}" -eq 1 ]; then
		rm -rf "$HOME/.config/$app"
		mv "$HOME/dotfiles/$app" "$HOME/.config/"
		echo "installed $app"
	else
		echo "skipped $app (not installed in system)"
	fi
}

while true; do
	
	echo "enter your choice to install"
	echo "1 - btop"
	echo "2 - cava"
	echo "3 - fastfetch"
	echo "4 - fish"
	echo "5 - foot"
	echo "6 - picom"
	echo "7 - rofi"
	echo "8 - vxwm"
    	echo "9 - save(everything)"
	echo "0 - exit"

	read -p ">> " answer
	case "$answer" in
	[1-7])
		install_cfg "${apps[$((answer-1))]}"
        ;;
        8)
		if [ "${vxwm:-0}" -eq 1 ]; then
              		if [ -d "$HOME/vxwm" ]; then
			rm -rf "$HOME/vxwm/config.h"
			mv "$HOME/dotfiles/vxwm/config.h" "$HOME/vxwm/"
			cd "$HOME/vxwm" || exit 1
			sudo make clean install
			cd - > /dev/null || exit 1
			echo "installed vxwm"
		else
			echo "~/vxwm does not exist."
		fi
		else
			echo "Skipped vxwm (not found in system or ~/vxwm)"
		fi
	;;
	9)
			mkdir -p savecfg
		for app in "${apps[@]}"; do
                	if [ "${!app:-0}" -eq 1 ]; then
				m_a_t "$HOME/.config/$app" "savecfg"
		fi
		done

		if [ "${vxwm:-0}" -eq 1 ] && [ -f "$HOME/vxwm/config.h" ]; then
			mkdir -p savecfg/vxwm
			m_a_t "$HOME/vxwm/config.h" "savecfg/vxwm"
		fi
	;;
	0|q|exit)
			echo "exit"
			break
	;;
	*)
			echo "invalid"
	;;
	esac
done

cd ~ || exit 1

rm -rf ~/dotfiles/
echo "rm -rf ~/dotfiles/"

echo "eng of script"
