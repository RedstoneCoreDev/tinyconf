# tinyconf

Copyright (c) 2026 RedstoneCoreDev. See LICENSE.
Made for tiny configuration files to use in shell scripts.

## Syntax

- **Comments**, declared with the line beginning with either # or //

```
# a comment
// this is also a comment
```

- **Items**, declared with not being any of these characters: # // \$

```
Item
Also Item
// No Item
```

- **Variables**, declared with the line beginning with \$ like this:
  ( spaces before and after = are ignored )

```
$PROJECT_DIR="/home/user/someproject"
$PROJECT_NAME="tinyconf"
$MAGICNUM=25600
```

- **Groups**, declared by one line above and below the group containing only the opening or closed parenthesis ( ) and an alphanumeric name. Cannot be nested.

```
(1
item
another item
Hi!
)

(a1phanumer1c
some item
tinyconf
idk
)
```

- **Escape**, declared with the line beginning with \\
  Escape these Symbols: # // \$ \\

```
\#item
# the line above is a item, this line is a comment
\\another item
// a comment between two items
\//another other item
\$another other other item
```

tinyconf would give you this then:

```
#item
\another item
//another other item
$another other other item
```

tinyconf ignores leading and trailing spaces, empty lines and comments.

### Commands

The following code prints all items from the configuration file:

```
./tinyconf.bash configfile.tinyconf
```

In this example it would output:

```
item
another item
Hi!
some item
tinyconf
idk
#a item
\another item
//item
```

#### Variables

The following code gives all variables from the configuration file:

```
./tinyconf.bash configfile.tinyconf var
```

In this example it would print:

```
/home/user/someproject
tinyconf
25600
```

Or declared as variables via declare from bash:

```
PROJECT_DIR="/home/user/someproject"
PROJECT_NAME="tinyconf"
MAGICNUM=25600
```

#### Specific variables

This command gives a specific Variable called MAGICNUM from the configuration file:

```
./tinyconf.bash configfile.tinyconf var MAGICNUM
```

In this example it would print:

```
25600
```

Or declared as variables via declare from bash:

```
MAGICNUM=25600
```

#### Specific Groups

```
./tinyconf.bash configfile.tinyconf group a1phanumer1c
```

In this example it would print out these items:

```
some item
tinyconf
idk
```

#### More Info

tinyconf declares variables and echo'es them so either you use it like this in your script:

```
VARIABLE=$(./tinyconf.bash configfile.tinyconf var PROJECT_DIR)
```

Which would give this variable called VARIABLE this value:

```
/home/user/someproject
```

Or you use it like this:

```
source ./tinyconf.bash configfile.tinyconf
```

Which will give you the variable name and value from the configuration file:

```
PROJECT_DIR=/home/user/someproject
```

You do not need to write the command like this:

```
./tinyconf.bash configfile.tinyconf var $VARIABLE
```

However, you can do it. It doesn't matter and the \$ will just be ignored.

The limit for configuration files is 25 KiB by default. You'll need to change it yourself if you should need that.

tinyconf does not look if the configuration file has the right extension (.tinyconf)

There are no inline comments in tinyconf.



#### Error codes

| Error Code | Meaning                    |
|:----------:| -------------------------- |
| 10         | Invalid Argument           |
| 11         | Missing Argument           |
| 12         | Variable / Group not found |
| 13         | File does not exist        |
| 14         | File exceeds size limit    |
