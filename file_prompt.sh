
file_prompt() {
    local files=()
    local paths=()

    echo "Enter filenames one at a time (type 'exit' to finish):"

    while true; do
        echo -n "File: "
        read filename

        if [[ "$filename" == "exit" ]]; then
            break
        fi

        if [[ -z "$filename" ]]; then
            continue
        fi

        # Find all matching files
        local found_files=($(find . -name "$filename" -type f 2>/dev/null))

        if [[ ${#found_files[@]} -eq 0 ]]; then
            echo "No files found matching '$filename'"
            continue
        elif [[ ${#found_files[@]} -eq 1 ]]; then
            # Only one file found, use it
            local selected_file="${found_files[1]}"
        else
            # Multiple files found, let user choose
            echo "Multiple files found:"
            for i in {1..${#found_files[@]}}; do
                echo "$i) ${found_files[$i]}"
            done
            echo -n "Select number (1-${#found_files[@]}): "
            read selection

            if [[ "$selection" =~ ^[0-9]+$ ]] && [[ "$selection" -ge 1 ]] && [[ "$selection" -le ${#found_files[@]} ]]; then
                local selected_file="${found_files[$selection]}"
            else
                echo "Invalid selection, skipping '$filename'"
                continue
            fi
        fi

        if [[ -f "$selected_file" ]]; then
            files+=("$selected_file")
            paths+=("$selected_file")
            echo "Added: $selected_file"
        else
            echo "File not found or not readable: $selected_file"
        fi
    done

    if [[ ${#files[@]} -eq 0 ]]; then
        echo "No files selected."
        return
    fi

    # Build the clipboard content
    local clipboard_content=""
    for file in "${files[@]}"; do
        if [[ -n "$clipboard_content" ]]; then
            clipboard_content+="\n\n"
        fi

        # Use appropriate comment syntax based on file extension
        local comment_prefix="#"
        case "${file##*.}" in
            tsx|ts|js|jsx|java|c|cpp|cc|h|hpp|cs|php|go|rs|kt|swift)
                comment_prefix="//"
                ;;
            py|sh|bash|zsh|rb|pl|yaml|yml|toml|conf|cfg|ini|r)
                comment_prefix="#"
                ;;
            html|xml|svg)
                comment_prefix="<!--"
                ;;
            css|scss|sass|less)
                comment_prefix="/*"
                ;;
            sql)
                comment_prefix="--"
                ;;
            *)
                comment_prefix="#"  # default
                ;;
        esac

        clipboard_content+="$comment_prefix $file\n"
        clipboard_content+="$(cat "$file")"
    done

    # Copy to clipboard
    echo -e "$clipboard_content" | pbcopy

    echo "Copied ${#files[@]} file(s) to clipboard:"
    for file in "${files[@]}"; do
        echo "  - $file"
    done
}
