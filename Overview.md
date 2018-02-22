Grammar file of tscc-compiler is similiar to that of yacc. Structure of the file is
```
[options] %% [grammar rules] %% [epilogue]
```
The options contains miscellaneous definations, such as token definations, token associativity, output language, and most importantly, the lexical rules.

Format of the grammar rules is similiar to yacc.

The epilogue is code to be copied to the end of the generated parser source without being modified.

## Lexic
- Identifiers are the same as those in ES5.
- Strings are bounded by ```"``` or ```'```, it may contains ordinary characters and escape characters start with ```\```, like ```\n```, ```\r```, ```\t```, ```\b```, ```\f```, plus character code like ```\xff50``` or ```\uff30```, where x and u are the same, and the code could be either ascii code or unicode.

## Comments
comments in grammar files are similiar to that of C. There are three types of comment:
```c
/* block comment */
```

```c
// line comment
```

```sh
# line comment begins with '#'
```