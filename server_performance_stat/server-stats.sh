#!/bin/bash 

exec 2>>/dev/null

header="\n%-8s %8s %8s     %-15s\n"
format="%-8s %8s %8s     %-15s\n"
divider===============
divider=$divider$divider


calculate_print (){


    if [[ -z $1 || -z $2 ]];then
        printf "Invalid input for \$1 or \$2.\n"
        return 1
    fi

    local total=$(printf '%s\n' "$1" | sed 's/[a-z]//gI')
    local current=$(printf '%s\n' "$2" | sed 's/[a-z]//gI')

    percent=$((100 * "${current%%.*}"/"${total%%.*}"))
    printf "%d%% \n" "$percent"
}


ram_status (){

    raw_free=$(free -h | sed -n '2p' | awk '{print $2,$3,$4}' 2>/dev/null) 
    raw_mem=$(ps -eo pid,comm,%mem --sort=-%mem | head -n6 | sed -E 's/^[[:space:]]+//' 2>/dev/null) 


    if [[ -n $raw_free ]] && [[ -n $raw_mem ]] ;then
        printf "$header" Total Used free 
        printf "$divider\n"
        [[ -n "$raw_free" ]] &&  printf "$format" $raw_free

    #    printf "$divider\n"
        [[ -n "$raw_mem" ]] && printf "\n%s\n" "$raw_mem"
    else
        printf "Error can't get Memory info.\n"
    fi   
}


cpu_status (){

    lscpu_output=$(lscpu)
    read -ra cpu_properies <<< "$lscpu_cpu_line"

    total_cpu=$(printf '%s\n' "$lscpu_output"| awk -F: '/CPU\(s\):/ {print $2}'|head -n 1|tr -d " ")
    thread_per_core=$(printf "%s\n" "$lscpu_output" | awk -F: '/Thread\(s\) per core:/ {print $2}' | tr -d " ")
    thread=$(($thread_per_core * 8))
    
    top_cpu_line=$(top -b -n1 | awk '/Cpu\(s\)/ {print $2,$4,$8}')

    # Get Top 5 Process
    top_5=$(ps -eo pid,comm,%cpu --sort=-%cpu | head -n 6 | sed -E 's/^[[:space:]]+//')


    printf "$header" "Total/thread" "User" "System" "IDLE"
    printf "%s\n" "$divider"
    printf "    $format" "$total_cpu/$thread" $top_cpu_line
    printf "\n%s\n" "$top_5"

}


disk_status (){

    raw_df_output=$(df -h /dev/sda1 /dev/nvme0n1p2 )
    raw_sda1=$(printf "%s" "$raw_df_output"| sed -n '2p' | awk '{print $2,$3,$4,$1}')
    raw_nvme=$(printf "%s" "$raw_df_output" | sed -n '3p' | awk '{print $2,$3,$4,$1}')

if [[ -n "$raw_df_output" ]] ;then

    printf "$header" "Total" "Used" "free" "FileSystem"
    printf "%s\n" $divider
    [[ -n "$raw_sda1" ]] &&  printf "$format" $raw_sda1 
    [[ -n "$raw_nvme" ]] &&  printf "$format" $raw_nvme 
else
    printf "Error: clould't read disk info.\n" >&2
fi
}


main (){
    cpu_status
    ram_status
    disk_status
}


main 

