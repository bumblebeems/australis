# Check installed Flatpaks against the image's preinstall defaults
check-flatpaks:
    #!/usr/bin/bash
    set -uo pipefail

    if ! command -v flatpak >/dev/null 2>&1; then
        echo "Error: flatpak command not found." >&2
        exit 1
    fi

    bold="" normal="" red="" green=""
    if [[ -t 1 ]]; then
        bold=$(tput bold 2>/dev/null || true)
        normal=$(tput sgr0 2>/dev/null || true)
        red=$(tput setaf 1 2>/dev/null || true)
        green=$(tput setaf 2 2>/dev/null || true)
    fi

    declare -A preinstall_files=()
    for dir in /usr/share/flatpak/preinstall.d /etc/flatpak/preinstall.d; do
        [[ -d $dir ]] || continue
        for file in "$dir"/*.preinstall; do
            [[ -e $file || -L $file ]] || continue
            preinstall_files[${file##*/}]="$file"
        done
    done

    preinstall_paths=()
    for file in "${preinstall_files[@]}"; do
        [[ -r $file && -s $file ]] && preinstall_paths+=("$file")
    done

    declare -A default_entries=()
    declare -A default_app_ids=()
    if (( ${#preinstall_paths[@]} )); then
        while IFS=$'\t' read -r id branch is_runtime; do
            [[ -n $id ]] || continue
            default_entries["${is_runtime}:${id}:${branch}"]=1
            (( is_runtime == 0 )) && default_app_ids["$id"]=1
        done < <(
            awk '
                function flush() {
                    if (name != "" && install == 1) {
                        print name "\t" branch "\t" is_runtime
                    }
                    name = ""
                }
                BEGIN { name = "" }
                FNR == 1 { flush() }
                {
                    sub(/\r$/, "")
                    gsub(/^[ \t]+|[ \t]+$/, "")
                    if ($0 == "" || $0 ~ /^[#;]/) next
                    if ($0 ~ /^\[/) {
                        flush()
                        if ($0 ~ /^\[Flatpak Preinstall[ \t]+.+\]$/) {
                            name = $0
                            sub(/^\[Flatpak Preinstall[ \t]+/, "", name)
                            sub(/\]$/, "", name)
                            gsub(/^[ \t]+|[ \t]+$/, "", name)
                            branch = "master"
                            is_runtime = 0
                            install = 1
                        }
                        next
                    }
                    if (name == "") next
                    eq = index($0, "=")
                    if (eq == 0) next
                    key = substr($0, 1, eq - 1)
                    val = substr($0, eq + 1)
                    gsub(/^[ \t]+|[ \t]+$/, "", key)
                    gsub(/^[ \t]+|[ \t]+$/, "", val)
                    lval = tolower(val)
                    if (key == "Branch") branch = val
                    else if (key == "IsRuntime") is_runtime = (lval == "true" || lval == "1" || lval == "yes") ? 1 : 0
                    else if (key == "Install") install = (lval == "false" || lval == "0" || lval == "no") ? 0 : 1
                }
                END { flush() }
            ' "${preinstall_paths[@]}"
        )
    fi

    declare -A installed_apps=()
    added_rows=()
    while IFS=$'\t' read -r app branch installation origin name; do
        [[ -n $app && $app != "-" ]] || continue
        installed_apps["$app"]=1
        if [[ -z ${default_app_ids["$app"]:-} ]]; then
            added_rows+=("${green}add${normal}"$'\t'"${app}"$'\t'"app"$'\t'"${branch}"$'\t'"${installation}"$'\t'"${origin}"$'\t'"${name}")
        fi
    done < <(
        flatpak list --app --columns=application,branch,installation,origin,name 2>/dev/null |
            awk -F'\t' 'BEGIN { OFS="\t" } { for (i = 1; i <= 5; i++) if ($i == "") $i = "-"; print $1, $2, $3, $4, $5 }'
    )

    declare -A installed_runtimes=()
    while IFS=$'\t' read -r runtime branch installation; do
        [[ -n $runtime ]] || continue
        installed_runtimes["${runtime}:${branch}"]=1
    done < <(flatpak list --runtime --columns=application,branch,installation 2>/dev/null)

    removed_rows=()
    default_installed_count=0

    for key in "${!default_entries[@]}"; do
        is_runtime=${key%%:*}
        rest=${key#*:}
        id=${rest%:*}
        branch=${rest##*:}

        if (( is_runtime )); then
            if [[ -n ${installed_runtimes["${id}:${branch}"]:-} ]]; then
                default_installed_count=$((default_installed_count + 1))
            else
                removed_rows+=("${red}del${normal}"$'\t'"${id}"$'\t'"runtime"$'\t'"${branch}"$'\t'"-"$'\t'"-"$'\t'"-")
            fi
        elif [[ -n ${installed_apps["$id"]:-} ]]; then
            default_installed_count=$((default_installed_count + 1))
        else
            removed_rows+=("${red}del${normal}"$'\t'"${id}"$'\t'"app"$'\t'"${branch}"$'\t'"-"$'\t'"-"$'\t'"-")
        fi
    done

    if (( ${#removed_rows[@]} )); then
        mapfile -t removed_rows < <(printf '%s\n' "${removed_rows[@]}" | LC_ALL=C sort -t$'\t' -k2,2f)
    fi
    if (( ${#added_rows[@]} )); then
        mapfile -t added_rows < <(printf '%s\n' "${added_rows[@]}" | LC_ALL=C sort -t$'\t' -k2,2f)
    fi

    rows=("${removed_rows[@]}" "${added_rows[@]}")

    if [[ -t 1 ]]; then
        if (( ${#rows[@]} )); then
            {
                printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
                    "${bold}TAG${normal}" "${bold}ID${normal}" "${bold}TYPE${normal}" \
                    "${bold}BRANCH${normal}" "${bold}INSTALL${normal}" "${bold}ORIGIN${normal}" "${bold}NAME${normal}"
                printf '%s\n' "${rows[@]}"
            } | column -t -s $'\t'
            echo
            echo "${bold}Summary:${normal} ${#removed_rows[@]} removed, ${#added_rows[@]} added (${default_installed_count} defaults installed)"
        else
            echo "${green}${bold}All ${default_installed_count} default Flatpaks are installed and no extra Flatpaks were found.${normal}"
        fi
    elif (( ${#rows[@]} )); then
        printf '%s\n' "${rows[@]}"
    fi
