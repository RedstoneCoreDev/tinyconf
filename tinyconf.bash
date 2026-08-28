#!/bin/bash

# Copyright (c) 2026 RedstoneCoreDev. See LICENSE.
# "Made because I can, just ignore my grammar"
# There are many comments so that everyone
# can understand it and learn from this

# let this run over itself and it will output
# the file without empty lines and comments

FILE=$1
ARGUMENT=$2
VARIABLE=$3

# 25KiB (25 * 1024) (picked because nice number)
# change only if needed
MAX_BYTES=25600

safe_exit() {
  local code=$1
  if [[ "${BASH_SOURCE[0]}" != "${0}" ]]; then
    return "$code" 2>/dev/null
  else
    exit "$code"
  fi
}

handle_variable() {
  local line="$1"

  # strip the $
  line="${line#\$}"

  # seperate name and value
  #
  # $var_name should be everything before the =
  # so %% which is remove and then =* which says everything after including =
  # overall everything after including = gets removed and the name is left
  var_name="${line%%=*}"
  # same here just opposite side
  # # is remove and *= is everything before including =
  # so overall everything before inclulding = gets removed and the value is left
  var_value="${line#*=}"

  # strip leading and trailing spaces
  #
  # "${var_value%%[![:space:]]*}" removes everything except those spaces
  # and then gives ${var_value#HERE} what to actually remove from the variable
  # the upper one removes leading spaces
  # and the bottom one removes trailing spaces
  var_value="${var_value#"${var_value%%[![:space:]]*}"}"
  var_value="${var_value%"${var_value##*[![:space:]]}"}"

  # same happens with the name
  var_name="${var_name#"${var_name%%[![:space:]]*}"}"
  var_name="${var_name%"${var_name##*[![:space:]]}"}"

  # strip the "" or '' indicating a string from value
  #
  # in the if statement =~ is used to indicate regex
  # \"(.*)\"$ this is the whole regex
  # the \ so called escape only escapes " because its special but here I want to use it literal
  # I check if before everything (.*) is a " and with $ if after everything (.*) is a "
  # then it groups everything except those " in (.*)
  # the same thing happens with '
  #
  # if there is " or ' it takes the first group with BASH_REMATCH[1] and stores it in $var_value
  if [[ "$var_value" =~ ^\"(.*)\"$ ]] || [[ "$var_value" =~ ^\'(.*)\'$ ]]; then
    var_value="${BASH_REMATCH[1]}"
  fi

  # this declares a global -g variable called var_name with the value $var_value
  declare -g "$var_name"="$var_value"
  echo "$var_value"
}

# if the file does not exist
if [[ ! -f "$FILE" ]]; then

  echo "File does not exist"
  safe_exit 13

# if the file is too big
elif [[ $(wc -c <"$FILE") -gt $MAX_BYTES ]]; then

  echo "Error: File '$FILE' exceeds $MAX_BYTES Bytes size limit."
  safe_exit 14

# if $ARGUMENT is empty
elif [[ -z "$ARGUMENT" ]]; then

  # IFS stands for Internal Field Seperator
  # This line of code reads every line of a file and stores it inside $line,
  # processes everything in the while loop and then goes to the next line.
  while IFS= read -r line; do

    # strips spaces - a bit further down there its explained [Vy:32p :) ]
    line="${line#"${line%%[![:space:]]*}"}"

    # \ is an escape and it escapes the escape because I want the \ to be literal
    # if the first char is a \ the line gets printed ithout the first char
    if [[ ${line:0:1} == "\\" ]]; then

      echo "${line:1}"

    # if the first char is $ or # or the first two chars are // or its an empty line, ignore it
    # [[ -z ${line//[[:space:]]/} ]] -z checks if its empty and after that is the variable $line without spaces
    elif [[ ${line:0:1} == "$" ]] || [[ ${line:0:1} == "#" ]] || [[ ${line:0:2} == "//" ]] || [[ -z ${line//[[:space:]]/} ]]; then

      continue

    else

      # anything else will get printed
      echo "$line"

    fi

    # This closes the while loop body
    # <redirects the input
    # $FILE has the given path to a file from the command
  done <"$FILE"

# if $ARGUMENT equals "var"
elif [[ "$ARGUMENT" == "var" ]]; then

  # if $VARIABLE is empty -> print / declare all variables
  if [[ -z "$VARIABLE" ]]; then

    # IFS stands for Internal Field Seperator
    # This line of code reads every line of a file and stores it inside $line,
    # processes everything in the while loop and then goes to the next line.
    while IFS= read -r line; do

      # strips spaces - its explained a bit further down
      line="${line#"${line%%[![:space:]]*}"}"

      if [[ ${line:0:1} == "$" ]]; then

        handle_variable "$line"

      fi

      # This closes the while loop body
      # <redirects the input
      # $FILE has the given path to a file from the command
    done <"$FILE"

  else
    # $VARIABLE is not empty -> print / declare specific variable

    # find and store the asked variable in $line
    line=$(grep -E "^\s*\\\$${VARIABLE}(\s*=\s*|\s*$)" "$FILE" | head -n 1)

    # if $line is empty
    if [[ -z "$line" ]]; then

      echo "Variable '$VARIABLE' not found."
      safe_exit 12

    else

      handle_variable "$line"

    fi

  fi

elif [[ "$ARGUMENT" == "group" ]]; then

  # if not empty
  if [[ ! -z $VARIABLE ]]; then

    # groups arent yet implemented
    echo "Groups haven't been implemented yet."
    safe_exit 0

  else

    echo "Missing Argument: $ARGUMENT requires group name."
    safe_exit 11

  fi

else

  echo "Invalid Argument: $ARGUMENT"
  safe_exit 10

fi
