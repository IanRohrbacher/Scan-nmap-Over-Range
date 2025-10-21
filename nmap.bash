#!/bin/bash

OUTPUTFILE="Results.txt"
mkdir -p "$(dirname "$OUTPUTFILE")"
: > "$OUTPUTFILE"

scan_open_ports=false

octet1=0
octet2=0

start_octet3=0
end_octet3=0

start_octet4=0
end_octet4=0

if ! command -v nmap >/dev/null 2>&1; then
    echo "nmap not found in PATH. Please install nmap and re-run this script." >&2
    exit 1
fi

echo "Starting nmap from $octet1.$octet2.$start_octet3.$start_octet4 to $octet1.$octet2.$end_octet3.$end_octet4"
for ((octet3=start_octet3; octet3<=end_octet3; octet3++)); do
    echo "Starting octet3: $octet3" >> "${OUTPUTFILE}"
    for ((octet4=start_octet4; octet4<=end_octet4; octet4++)); do
        ip="$octet1.$octet2.$octet3.$octet4"
    # name will be extracted from nmap output (nmap prints a "Nmap scan report for ..." line)
    name=""

        if [ "$scan_open_ports" = true ]; then

            # Run nmap to find open ports. --open shows only open ports; -Pn skips host discovery.
            nmap_output=$(nmap -Pn -sV --open "$ip" 2>/dev/null)

            # Extract reported name from the nmap output, if present
            report_line=$(echo "$nmap_output" | sed -n 's/^Nmap scan report for //p' | head -n1)
            if [[ -n "$report_line" ]]; then
                if echo "$report_line" | grep -q '('; then
                    paren=$(echo "$report_line" | sed -n 's/.*(\([^)]*\)).*/\1/p')
                    if [[ "$paren" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
                        # parenthesis contains IP, so the hostname (if any) is before the parentheses
                        name=$(echo "$report_line" | sed 's/ ([^)]*)$//')
                    else
                        # parenthesis contains hostname
                        name="$paren"
                    fi
                else
                    name="$report_line"
                fi
            else
                name="<no-reverse>"
            fi

            # Extract lines that look like open port entries, e.g. "22/tcp   open   ssh"
            ports=$(echo "$nmap_output" | grep -E '^[0-9]+\/(tcp|udp)\s+open' || true)

            if [[ -n "$ports" ]]; then
                echo "$ip: ${name:-<no-reverse>}" >> "${OUTPUTFILE}"
                echo "PORT     STATE SERVICE" >> "${OUTPUTFILE}"
                echo "$ports" >> "${OUTPUTFILE}"
                echo "------------------------------------" >> "${OUTPUTFILE}"
            fi
        else
            # Only check whether the host is up (no port scanning). If up, log IP and name.
            host_output=$(nmap -sn "$ip" 2>/dev/null)
            if echo "$host_output" | grep -q "Host is up"; then
                # try to extract a reported name from the host discovery output
                report_line=$(echo "$host_output" | sed -n 's/^Nmap scan report for //p' | head -n1)
                if [[ -n "$report_line" ]]; then
                    if echo "$report_line" | grep -q '('; then
                        paren=$(echo "$report_line" | sed -n 's/.*(\([^)]*\)).*/\1/p')
                        if [[ "$paren" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
                            name=$(echo "$report_line" | sed 's/ ([^)]*)$//')
                        else
                            name="$paren"
                        fi
                    else
                        name="$report_line"
                    fi
                else
                    name="<no-reverse>"
                fi

                echo "$ip: ${name:-<no-reverse>}" >> "${OUTPUTFILE}"
            fi
        fi
    done
done
echo "nmap completed." >> "$OUTPUTFILE"
echo "nmap completed. Results saved in $OUTPUTFILE"
