#!/bin/bash 

print_row (){

    name="$1"
    value="$2"
    if [[ -n "$3" ]];then
        value="${2} ${3}"
    fi
    printf "|%-10s|%-10s|\n" "$name" "$value"
}

print_divider (){
    printf "%s\n" '-----------------------'
}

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


get_cpu (){
    
    lscpu_output=$(lscpu)
    read -ra cpu_properies <<< "$lscpu_cpu_line"

    
    total_cpu=$(printf '%s\n' "$lscpu_output"| awk -F: '/CPU\(s\):/ {print $2}'|head -n 1|tr -d " ")
    thread_per_core=$(printf "%s\n" "$lscpu_output" | awk -F: '/Thread\(s\) per core:/ {print $2}' | tr -d " ")



    top_cpu_line=$(top -b -n1 | awk '/Cpu\(s\)/ {print}')
    read -ra top_cpu_fileds <<< "$top_cpu_line"

    cpu_user_usage="${top_cpu_fileds[1]}"
    cpu_system_usage="${top_cpu_fileds[3]}"
    cpu_idle_usage="${top_cpu_fileds[7]}"

    # Get Top 5 Process
    top_5=$(ps -eo pid,comm,%cpu --sort=-%cpu | head -n 6)
}


get_mem (){

    free_output=$(free -h| awk '/Mem:/')
    total_mem=$(printf '%s' "$free_output" | awk '{print $2}')
    used_mem=$(printf '%s' "$free_output" | awk '{print $3}')
    free_mem=$(printf '%s' "$free_output" | awk '{print $4}')
    

}


#calculate_print 

get_mem


printf "Memory stat\n"
print_divider
print_row "Total" "$total_mem" $(calculate_print '100' '0') 
print_row "Used" "$used_mem"   $(calculate_print "$total_mem" "$used_mem")
print_row "Free" "$free_mem" $(calculate_print "$total_mem" "$free_mem")
print_divider



get_cpu

printf "CPU stat\n"
printf "Total CPU = %2s\n" "$total_cpu"
printf "Thread    = %2s\n" "$(($thread_per_core * $total_cpu))"
print_divider
print_row "User" "$cpu_user_usage"
print_row "System" "$cpu_system_usage"
print_row "IDLE" "$cpu_idle_usage"
print_divider

printf "Top 5 command who consume CPU:\n"
printf "%s\n" "$top_5"



