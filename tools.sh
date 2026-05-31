split2() {
    if [ $# -ne 2 ]; then
        echo "Usage: split2 <input_file> <split_address>"
        echo "Address can be decimal (e.g., 4096) or hex (e.g., 0x1000)."
        return 1
    fi
    local split_address=$(($2))
    dd if="$1" of="$1.p1" bs=4M count=$split_address iflag=count_bytes 2>/dev/null
    dd if="$1" of="$1.p2" bs=4M skip=$split_address iflag=skip_bytes 2>/dev/null
}

allsame() {
    if [ $# -lt 2 ] || [ $# -gt 4 ]; then
        echo "Usage: allsame <input_file> <byte> [start_addr] [length]"
        echo "Address and length can be decimal (e.g., 4096) or hex (e.g., 0x1000)."
        return 1
    fi

    local input_file=$1
    local byte="$(printf '\\x%02x' $2)"
    local start_addr=${3:-0}
    local length
    if [ -z "$4" ]; then
        local file_size=$(wc -c < "$input_file")
        length=$(( file_size - $((start_addr)) ))
    else
        length=$4
    fi

    diff <(xxd -s $start_addr -l $length $input_file) <(head -c $(($length)) /dev/zero | sed "s/\x00/$byte/g" | xxd)
}
