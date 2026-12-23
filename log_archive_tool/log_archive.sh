#!/bin/bash

set -euo pipefail

input_dir=""
output_dir=""

usage(){

    format="%-2s AND %-2s : \n\t%s\n"

    printf "\nUsage: \n"
    printf "$format" "-i" "--input" "That log file directory who you want archive it." \
        "-o" "--output" "The output directory who you want stor compressed log file."
}

argument_parser(){

    if [ $# == 0 ];then
        printf "Error: pass at least one argument\n"
        usage 
        exit 1
    fi

    while [[ "$#" -gt 0 ]];do

        case "$1" in
            "-i" | "--input")
                input_dir="$2"
                shift 2
                ;;
            "-o" | "--output")
                output_dir="$2"
                shift 2
                ;;
            "-h" | "--help")
                usage
                exit 0
                ;;
            *)
                printf "ERROR: Unknown argument %s\n" "$1"
                exit 1
                ;;
        esac

    done
    printf "Input file :  %s\n" "$input_dir"
    printf "Output file : %s\n" "$output_dir"
}



main(){

    argument_parser "$@"
}


main "$@"
