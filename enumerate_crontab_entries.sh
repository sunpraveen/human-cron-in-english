#!/bin/bash
#######################################################################
# Bash script                                                         #
# Author: Praveen B K                                                 #
# Description: displays current user's crontab in human readable form #
# License: licenced GNU / GPL                                         #
# Usage: ./enumerate_crontab_entries.sh                               #
# Original Source: https://github.com/inthuriel/human-cron            #
#######################################################################

# if [[ -z $1 ]]; then
#     # echo "Podaj uzytkownika CRON, dla ktorego wyswietlic tabele"
#     echo "Enter the Username - else this script won't work!"
#     exit 1
# fi

# echo -e "Lista komend do wykonania dla uzytkownika $1\n"
## In English
if [[ $(crontab -l | grep -v "#" | wc -l ) -eq 0 ]]; then
    echo "The user - '$(whoami)' - doesn't have crontab enabled. So, nothing to enumerate. Exiting....."
    exit 0
else
    echo -e "List of commands to be executed by the user - $(whoami)\n"
    # crontab -l -u $1 | while read line
    crontab -l | while read line
    do 
        if [[ ! $line =~ ^\# && ! -z $line ]]; then
            COMBINED_DATE=0
            TIME_str=""
            DATE_str=""

            #explode to values
            COMMAND=`echo "$line" | sed 's/^\(.\{1,8\} \)\{5\}//'`
            MINUTES=`echo "$line" |cut -d" " -f1`
            HOUR=`echo "$line" |cut -d" " -f2`
            MONTH_DAY=`echo "$line" |cut -d" " -f3`
            MONTH=`echo "$line" |cut -d" " -f4`
            WEEK_DAY=`echo "$line" |cut -d" " -f5`

            #command string
            # ECHO_str="komenda $COMMAND zostanie wykonana"
            ECHO_str="Command - '${COMMAND}' - will be executed"

            #process values
                #hours
                if [[ ! ${HOUR} =~ ^\*$ && ! -z ${HOUR} ]]; then
                    if [[ ${HOUR} =~ ^\*\/[0-9]{1,2}$ && ! -z ${HOUR} ]]; then
                        NUM_HOUR=`echo "${HOUR}" |cut -d"/" -f2`;
                        # HR_str="co ${NUM_HOUR} godzin";
                        HR_str="every ${NUM_HOUR} hour(s)";
                    elif [[ ${HOUR} =~ ^[0-9]{1,2}$ && ! -z ${HOUR} ]]; then
                        # HR_str="o godzinie ${HOUR}"
                        HR_str="at ${HOUR}"
                        COMBINED_DATE=1
                    elif [[ ${HOUR} =~ ^[0-9]{1,2}-[0-9]{1,2}$ && ! -z ${HOUR} ]]; then
                        FR_NUM_HOUR=`echo "${HOUR}" |cut -d"-" -f1`;
                        TO_NUM_HOUR=`echo "${HOUR}" |cut -d"-" -f2`;
                        # HR_str="pomiedzy godzina ${FR_NUM_HOUR} a ${TO_NUM_HOUR}"
                        HR_str="between ${FR_NUM_HOUR} and ${TO_NUM_HOUR}"
                    elif [[ ${HOUR} =~ ^[0-9]{1,2}-[0-9]{1,2}\/[0-9]{1,2}$ && ! -z ${HOUR} ]]; then
                        NUM_HOUR=`echo "${HOUR}" |cut -d"/" -f2`;
                        HOUR_RANGE=`echo "${HOUR}" |cut -d"/" -f1`;
                        FR_NUM_HOUR=`echo "${HOUR_RANGE}" |cut -d"-" -f1`;
                        TO_NUM_HOUR=`echo "${HOUR_RANGE}" |cut -d"-" -f2`;
                        # HR_str="pomiedzy godzina $FR_NUM_HOUR a $TO_NUM_HOUR, co $NUM_HOUR godziny"
                        HR_str="between ${FR_NUM_HOUR} and ${TO_NUM_HOUR}, every ${NUM_HOUR} hour(s)"
                    fi
                else
                    HR_str=""
                fi

                #minutes
                if [[ ! ${MINUTES} =~ ^\*$ && ! -z ${MINUTES} ]]; then
                    if [[ ${MINUTES} =~ ^\*\/[0-9]{1,2}$ && ! -z ${MINUTES} ]]; then
                        NUM_MINUTES=`echo "${MINUTES}" |cut -d"/" -f2`
                        # MIN_str="co $NUM_MINUTES minut"
                        MIN_str="every ${NUM_MINUTES} minutes"
                    elif [[ $COMBINED_DATE == 1 ]]; then
                        if [[ ! ${MINUTES} =~ ^\*$ && ! -z ${MINUTES} ]]; then
                            MIN_str="${MINUTES}"
                        else
                            # MIN_str="w ${MINUTES} minucie"
                            MIN_str="in ${MINUTES} minute(s)"
                        fi
                    elif [[ ${MINUTES} =~ ^[0-9]{1,2}-[0-9]{1,2}$ && ! -z ${MINUTES} ]]; then
                        FR_NUM_MINUTES=`echo "${MINUTES}" |cut -d"-" -f1`;
                        TO_NUM_MINUTES=`echo "${MINUTES}" |cut -d"-" -f2`;
                        # MIN_str="pomiedzy ${FR_NUM_MINUTES} a ${TO_NUM_MINUTES} minuta"
                        MIN_str="between ${FR_NUM_MINUTES} and ${TO_NUM_MINUTES} minute(s)"
                    elif [[ ${MINUTES} =~ ^[0-9]{1,2}-[0-9]{1,2}\/[0-9]{1,2}$ && ! -z ${MINUTES} ]]; then
                        NUM_MINUTES=`echo "${MINUTES}" |cut -d"/" -f2`;
                        MINUTES_RANGE=`echo "${MINUTES}" |cut -d"/" -f1`;
                        FR_NUM_MINUTES=`echo "${MINUTES_RANGE}" |cut -d"-" -f1`;
                        TO_NUM_MINUTES=`echo "${MINUTES_RANGE}" |cut -d"-" -f2`;
                        # MIN_str="pomiedzy ${FR_NUM_MINUTES} a ${TO_NUM_MINUTES} minuta, co ${NUM_MINUTES} minuty"
                        MIN_str="between ${FR_NUM_MINUTES} and ${TO_NUM_MINUTES} minute, every ${NUM_MINUTES} minutes"
                    fi
                else
                    MIN_str=""
                fi

                #day of month
                if [[ ! ${MONTH_DAY} =~ ^\*$ && ! -z ${MONTH_DAY} ]]; then
                    if [[ ${MONTH_DAY} =~ ^\*\/[0-9]{1,2}$ && ! -z ${MONTH_DAY} ]]; then
                        NUM_MONTH_DAY=`echo "${MONTH_DAY}" |cut -d"/" -f2`
                        # MON_D_str="co $NUM_MONTH_DAY dni"
                        MON_D_str="every ${NUM_MONTH_DAY} days"
                    elif [[ ${MONTH_DAY} =~ ^[0-9]{1,2}$ && ! -z ${MONTH_DAY} ]]; then
                        # MON_D_str="${MONTH_DAY} dnia miesiaca"
                        MON_D_str="${MONTH_DAY} day of the month"
                    elif [[ ${MONTH_DAY} =~ ^[0-9]{1,2}-[0-9]{1,2}$ && ! -z ${MONTH_DAY} ]]; then
                        FR_NUM_MONTH_DAY=`echo "${MONTH_DAY}" |cut -d"-" -f1`;
                        TO_NUM_MONTH_DAY=`echo "${MONTH_DAY}" |cut -d"-" -f2`;
                        # MON_D_str="pomiedzy $FR_NUM_MONTH_DAY a $TO_NUM_MONTH_DAY dniem miesiaca"
                        MON_D_str="between ${FR_NUM_MONTH_DAY} and ${TO_NUM_MONTH_DAY} day of the month"
                    elif [[ ${MONTH_DAY} =~ ^[0-9]{1,2}-[0-9]{1,2}\/[0-9]{1,2}$ && ! -z ${MONTH_DAY} ]]; then
                        NUM_MONTH_DAY=`echo "${MONTH_DAY}" |cut -d"/" -f2`;
                        MONTH_DAY_RANGE=`echo "${MONTH_DAY}" |cut -d"/" -f1`;
                        FR_NUM_MONTH_DAY=`echo "${MONTH_DAY_RANGE}" |cut -d"-" -f1`;
                        TO_NUM_MONTH_DAY=`echo "${MONTH_DAY_RANGE}" |cut -d"-" -f2`;
                        # MON_D_str="pomiedzy $FR_NUM_MONTH_DAY a $TO_NUM_MONTH_DAY dniem miesiaca, co $NUM_MONTH_DAY dni"
                        MON_D_str="between ${FR_NUM_MONTH_DAY} and ${TO_NUM_MONTH_DAY} day of the month, every $NUM_MONTH_DAY days"
                    fi
                else
                    MON_D_str=""
                fi

                #month
                if [[ ! ${MONTH} =~ ^\*$ && ! -z ${MONTH} ]]; then
                    if [[ ${MONTH} =~ ^\*\/[0-9]{1,2}$ && ! -z ${MONTH} ]]; then
                        NUM_MONTH=`echo "${MONTH}" |cut -d"/" -f2`
                        # MON_str="co $NUM_MONTH miesiecy"
                        MON_str="every ${NUM_MONTH} months"
                    elif [[ ${MONTH} =~ ^[0-9]{1,2}$ && ! -z ${MONTH} ]]; then
                        MON_str="w ${MONTH} miesiacu"
                        MON_str="in ${MONTH} month(s)"
                    elif [[ ${MONTH} =~ ^[0-9]{1,2}-[0-9]{1,2}$ && ! -z ${MONTH} ]]; then
                        FR_NUM_MONTH=`echo "${MONTH}" |cut -d"-" -f1`;
                        TO_NUM_MONTH=`echo "${MONTH}" |cut -d"-" -f2`;
                        # MON_str="pomiedzy ${FR_NUM_MONTH} a ${TO_NUM_MONTH} miesiacem"
                        MON_str="between ${FR_NUM_MONTH} and ${TO_NUM_MONTH} month"
                    elif [[ ${MONTH} =~ ^[0-9]{1,2}-[0-9]{1,2}\/[0-9]{1,2}$ && ! -z ${MONTH} ]]; then
                        NUM_MONTH=`echo "${MONTH}" |cut -d"/" -f2`;
                        MONTH_RANGE=`echo "${MONTH}" |cut -d"/" -f1`;
                        FR_NUM_MONTH=`echo "${MONTH_RANGE}" |cut -d"-" -f1`;
                        TO_NUM_MONTH=`echo "${MONTH_RANGE}" |cut -d"-" -f2`;
                        # MON_str="pomiedzy $FR_NUM_MONTH a $TO_NUM_MONTH miesiacem, co $NUM_MONTH miesiecy"
                        MON_str="between ${FR_NUM_MONTH} and ${TO_NUM_MONTH} month, every ${NUM_MONTH} month(s)"
                    fi
                else
                    MON_str=""
                fi

                #week day
                if [[ ! ${WEEK_DAY} =~ ^\*$ && ! -z ${WEEK_DAY} ]]; then
                    if [[ ${WEEK_DAY} =~ ^\*\/[0-9]{1,2}$ && ! -z ${WEEK_DAY} ]]; then
                        NUM_WEEK=`echo "${WEEK_DAY}" |cut -d"/" -f2`
                        # WEK_str="co $NUM_WEEK dni tygodnia"
                        WEK_str="every ${NUM_WEEK} days of the week"
                    elif [[ ${WEEK_DAY} =~ ^[0-9]{1,2}$ && ! -z ${WEEK_DAY} ]]; then
                        # WEK_str="${WEEK_DAY} dnia tygodnia"
                        WEK_str="${WEEK_DAY} day of the week"
                    elif [[ ${WEEK_DAY} =~ ^[0-9]{1,2}-[0-9]{1,2}$ && ! -z ${WEEK_DAY} ]]; then
                        FR_NUM_WEEK_DAY=`echo "${WEEK_DAY}" |cut -d"-" -f1`;
                        TO_NUM_WEEK_DAY=`echo "${WEEK_DAY}" |cut -d"-" -f2`;
                        # WEK_str="pomiedzy $FR_NUM_WEEK_DAY a $TO_NUM_WEEK_DAY dniem tygodnia"
                        WEK_str="between ${FR_NUM_WEEK_DAY} and ${TO_NUM_WEEK_DAY} day of the week"
                    elif [[ ${WEEK_DAY} =~ ^[0-9]{1,2}-[0-9]{1,2}\/[0-9]{1,2}$ && ! -z ${WEEK_DAY} ]]; then
                        NUM_WEEK_DAY=`echo "${WEEK_DAY}" |cut -d"/" -f2`;
                        WEEK_DAY_RANGE=`echo "${WEEK_DAY}" |cut -d"/" -f1`;
                        FR_NUM_WEEK_DAY=`echo "$WEEK_DAY_RANGE" |cut -d"-" -f1`;
                        TO_NUM_WEEK_DAY=`echo "$WEEK_DAY_RANGE" |cut -d"-" -f2`;
                        # MON_str="pomiedzy $FR_NUM_WEEK_DAY a $TO_NUM_WEEK_DAY dniem tygodnia, co $NUM_WEEK_DAY dni"
                        MON_str="between ${FR_NUM_WEEK_DAY} and ${TO_NUM_WEEK_DAY} day of the week, every ${NUM_WEEK_DAY} days"
                    fi
                else
                    WEK_str=""
                fi

            #generate string for end user
            if [[ $COMBINED_DATE == 1 ]]; then
                if [[ $MIN_str =~ ^[0-9]{1}$ ]]; then
                    MIN_str="0$MIN_str"
                fi;                 
                TIME_str="$HR_str:$MIN_str, "
            else
                if [[ ! -z $HR_str ]]; then
                    TIME_str="$HR_str, "
                else
                    TIME_str="$TIME_str$MIN_str, "
                fi
            fi

            if [[ ! -z $WEK_str || ! -z $MON_str || ! -z $MON_D_str ]]; then
                if [[ ! -z $WEK_str ]]; then
                    DATE_str="$WEK_str, "
                fi; 
                if [[ ! -z $MON_str ]]; then
                    DATE_str="$DATE_str$MON_str, "
                fi; 
                if [[ ! -z $MON_D_str ]]; then
                    DATE_str="$DATE_str$MON_D_str, "
                fi;                 
            else
                # DATE_str="codziennie"
                DATE_str="everyday"
            fi 

            # if [[ $DATE_str =~ ^codziennie$ ]]; then
            if [[ $DATE_str =~ ^everyday$ ]]; then
                echo "-+ ${ECHO_str} ${DATE_str} ${TIME_str}" | sed 's/.\{2\}$//'
            else                
                echo "-+ ${ECHO_str} ${TIME_str} ${DATE_str}" | sed 's/.\{2\}$//'
            fi; 

            echo "--"   
        fi
    done
    exit 0
fi
