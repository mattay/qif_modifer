#!/usr/bin/env bash

# Define file paths
transactions_qif="$HOME/Downloads/transactions.qif"
transactions_withMemos_qif="$HOME/Downloads/transactions_withMemos.qif"
pattern_transactions="$HOME/Downloads/transactions*.qif"

DEV_MODE=false

cleanup_existing_transaction_qif() {
    transaction_files=()
    while IFS= read -r file; do
        transaction_files+=("$file")
    done < <(find "$HOME/Downloads"  \( -name 'transactions.qif' -o -name 'transactions (*).qif' -o -name 'transactions(*).qif' \) -print0 | xargs -0 ls -t)


    if [[ ${#transaction_files[@]} -gt 0 ]]; then
        newest_file="${transaction_files[0]}"

        # Remove all other files except the renamed one
        for ((i=1; i<${#transaction_files[@]}; i++)); do
            echo "Removed files:"
            rm -v "${transaction_files[$i]}"
        done

        # If the newest file is not already transactions.qif, rename it
        if [[ "$newest_file" != "$transactions_qif" ]]; then
            mv -v "$newest_file" "$transactions_qif"
        fi
    fi
}


main() {

    # Check if transactions_withMemos.qif exists
    if [ -f "$transactions_withMemos_qif" ]; then
        # Transformation has already been done.
        echo "Removed files:"
        rm -v "$transactions_withMemos_qif"
    fi

    cleanup_existing_transaction_qif

    if [ -f "$transactions_qif" ]; then
        # Run cargo if transactions.qif exists
        if test "$DEV_MODE" = true; then
            echo "[Dev Mode]"
            cargo run "$transactions_qif" "$transactions_withMemos_qif"
        else
            ./target/release/ynab_import "$transactions_qif" "$transactions_withMemos_qif"
            echo "Generated"
            ls $transactions_withMemos_qif
        fi

    else
        echo "Please download qif transaction file"
    fi
}


main
