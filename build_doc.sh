#!/bin/bash
for file in `ls *.md`;
do
    echo $file
    markdown $file > ${file%%.*};
done
