function drawLine {
    n=$1
    for i in $(seq 1  $n); do echo -n "-"; done
}
function exitstatus {
    if [[ $EXIT == 0 ]]; then
        echo '\[\e[3m\]\[\e[1;32m\]SUCCESS\[\e[0m\]'
    else
        echo '\[\e[1m\]\[\e[5;31m\]FAILURE\[\e[0m\]'
    fi
}

function topLine {
    width=`tput cols`
    dateLength=" `date "+%a %d %b %T %Y" | wc -c`"
    width=$(expr $width / 2 - $dateLength / 2 - 2)
    echo -n "\[\e[;40m\]"
    echo -n "["
    drawLine $width
    echo -n " `date "+%a %d %b %T %Y"` "
    [ $(expr `tput cols` % 2) -eq 1 ] && echo -n "-"
    drawLine $width
    echo -n "]\n"
    echo -n "\[\e[0;0m\]"
}

function middleLine {
    width=`tput cols`
    middle="\[\e[39m\]User: \[\e[1;36m\]\u\[\e[0m\]"
    [ $width -le 40 ] && echo -n $middle '\n' && return
    middle+=" | \[\e[39m\]Hostname: \[\e[1;32m\]\H\[\e[0m\]"
    [ $width -le 60 ] && echo -n $middle '\n' && return
    middle+=" | \[\e[39m\]Number of Jobs: \[\e[1;35m\]\j\[\e[0m\]"
    [ $width -le 80 ] && echo -n $middle '\n' && return
    middle+=" | \[\e[39m\]Exit Status: "`exitstatus`"\[\e[0m\]"
    [ $width -le 105 ] && echo -n $middle '\n' && return
    middle+=" | \[\e[39m\]Real Time: \[\e[1;35m\]${ELAPSED_MINUTES}m ${ELAPSED_SECONDS}s ${ELAPSED_MILLIS}ms\[\e[0m\]\033[K\n"
    echo -n $middle
}

function bottomLine {
    #ligne du bas, un prompt un peu plus classique
    echo -n "\[\e[1;31m\]\!\[\e[0m\]:\[\e[1;32m\][\w] > \[\e[0m\]"
}

function getPS1 {
    EXIT="$?" #récupère la valeur de retour de la commande et la garde dans une variable

    #récupère et calcule le temps d'execution en minutes secondes et millisecondes
    [ -z $START_TIME ] && START_TIME=$(date +%s%3N)
    ELAPSED_TIME=$(expr $(date +%s%3N) - $START_TIME)
    ELAPSED_MINUTES=$(expr $ELAPSED_TIME / 60000)
    ELAPSED_SECONDS=$(expr $(expr $ELAPSED_TIME / 1000) % 60)
    ELAPSED_MILLIS=$(expr $ELAPSED_TIME % 1000 )

    PS1=`topLine``middleLine``bottomLine`
}

#On met une commande qui s'execute à la place du prompt
PROMPT_COMMAND=getPS1

#on commence un timer pour récupérer le temps d'execution de la dernière commande
function startTimer {
    [ "$BASH_COMMAND" = "getPS1" ] && return #on ne veut pas 'reset' le timer avant d'afficher le prompt sinon on affiche le temps d'exec du prompt.
    START_TIME=$(date +%s%3N)

}

#un trap sur DEBUG va s'executer à chaque commande executée, ici startTimer
trap startTimer DEBUG