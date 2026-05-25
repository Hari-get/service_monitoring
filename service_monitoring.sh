#!/bin/bash

Red="\033[0;31m"
if [[ "$EUID" -ne 0 ]] 
then

     echo -e "${Red}!only root user able to execute the script!${NC}"
     exit
fi 
#colour variable 
Red="\033[0;31m"
Green="\033[0;32m" 
Blue="\033[0;34m"
Yellow="\033[1;33m"
NC="\033[0m" 

#variable  
service=(ssh nginx firewalld docker vsftpd)
ser_len="${#service[*]}"

#----------user interaction-------------#
echo -e "${Blue}1. check all service${NC}"
echo -e "${Blue}2. check single service${NC}"
echo -e  "${Blue}3. view log${NC}"
echo -e  "${Blue}4. Restart specific service${NC}"
echo -e "${Blue}5. Restart all service${NC}"
read -p "choose the option :" option
if [[ -z "$option" ]]
then
     echo "!invalid please choose option!"
     exit
fi
#------------check all the service-----------------# 
if [[ "$option" -eq 1 ]]
then 
echo -e "${Yellow}============================Service-Status================${NC}"
for((i=0;i<ser_len;i++))
do
if systemctl is-active --quiet "${service[$i]}" 
then
   echo -e "${Green} $(systemctl show ${service[$i]} --property=ActiveEnterTimestamp | cut -d= -f2)  ${service[$i]} is already active ${NC}"
else
      echo -e "${Red}$(systemctl show ${service[$i]} --property=ActiveEnterTimestamp | cut -d= -f2) ${service[$i]} is not active ${NC}" 
fi
done 
fi

#--------------check single service-----------# 
if [[ "$option" -eq  2 ]]
then
     read -p "Enter the service name :" service_name 
     if [[ -z "$service_name" ]]
then
     echo  "please enter the service!"
     read -p "Enter the service name :" service_name 
else
      echo -n -e "${Green} Loading:${NC}"
       for i in {1..5}
       do
          echo -n -e "${Green}#${NC}"
          sleep 0.2
       done
      echo -e "${Green}$(systemctl status $service_name)${NC}"
fi
fi
#----------------view log------------------#  
if [[ "$option" -eq 3 ]]
then
     read -p "Enter the service name :" log 
if [[ -z "$log" ]]
then
     echo -e "${Yellow}invaild please enter the service name!${NC}"
     read -p "Enter the service name :" log
else 
       echo -n -e "${Green} Loading:${NC}"
       for i in {1..5}
       do
          echo -n -e "${Green}#${NC}"
          sleep 0.2
       done
       echo -e "${Green}100%${NC}"
       echo -e "${Green}$log log => $(date)${NC}" 
       echo -e "${Blue}$(journalctl -u $log -n 5)${NC}"
fi
fi

#------------Reset specific service--------#
if [[ "$option" -eq 4 ]]
then
     read -p "please enter the service :" specific 
if [[ -z "$specific" ]]
then
     echo -e "${Yellow}!invalid specific service name${NC}" 
     read -p "please enter the service :" specific
else
     echo -n -e "${Green} Loading:${NC}"
       for i in {1..5}
       do
          echo -n -e "${Green}#${NC}"
          sleep 0.2
       done
     echo -e "${Green}100%${NC}"
     echo "$(systemctl restart $specific)"
     echo -e "${Green}$specific is successfully reset${NC}" 
fi
fi

#------------Reset all service ----------#
if [[ "$option" -eq 5 ]]
then
    echo -e "${Yellow}Are you sure!${NC}"
    echo -e "${Yellow}NO${NC}"
    echo -e "${Yellow}Yes${NC}"

    read -p "Please select the option : " sure

    if echo "$sure" | grep -i "no" 
    then
        echo "ok"
        exit
    else
        ser_len=${#service[@]}

        for ((i=0; i<ser_len; i++))
        do
            systemctl restart "${service[$i]}"
            echo -e "${Green}${service[$i]} service restarted successfully${NC}"
        done

        echo -e "${Green}All services restarted successfully (${#service[@]} services)${NC}"
    fi
fi

