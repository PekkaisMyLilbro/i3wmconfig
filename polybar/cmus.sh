#!/bin/bash

prepend_zero () {
        seq -f "%02g" $1 $1
}

if cmus-remote -Q >/dev/null 2>&1; then
        status=$(cmus-remote -Q)

        # Получаем данные о времени
        position=$(echo "$status" | grep position | cut -c 10-)
        duration=$(echo "$status" | grep duration | cut -c 10-)

        if [ -n "$position" ] && [ -n "$duration" ]; then
                # Прибавляем 1 секунду для компенсации задержки вывода Полибара
                position=$((position + 1))
                
                # Защита на случай, если +1 превысит общую длительность трека
                if [ "$position" -gt "$duration" ]; then
                        position=$duration
                fi

                minutes1=$(prepend_zero $(($position / 60)))
                seconds1=$(prepend_zero $(($position % 60)))
                minutes2=$(prepend_zero $(($duration / 60)))
                seconds2=$(prepend_zero $(($duration % 60)))
                time_str="[$minutes1:$seconds1/$minutes2:$seconds2]"
        fi

        # Пробуем достать артиста и название из тегов
        artist=$(echo "$status" | grep "tag artist" | cut -c 12-)
        song=$(echo "$status" | grep "tag title" | cut -c 11-)

        if [ -n "$artist" ] && [ -n "$song" ]; then
                echo "$artist - $song $time_str"
        else
                # Если тегов нет, вытаскиваем имя файла из пути
                file_path=$(echo "$status" | grep "file " | cut -c 6-)
                file_name=$(basename "$file_path")
                echo "${file_name%.*} $time_str"
        fi
else
        echo "cmus не запущен"
fi
