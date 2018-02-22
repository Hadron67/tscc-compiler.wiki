The output source code consists of two parts: Tables for tokenizer and parser, and the parser's class defination. All internal functions and variables start with ```jj```, so you should avoid using prefix ```jj``` in the action blocks. 

The specific source code depends on output language.

## Typescript
For typescript, these definations will be generated:

### Token class
Tokens are used in the tokenizer. When a token is emitted, it can be accessed through variable ```$token``` in the action of the lexical rule (see [[Actions]] for a detailed explanation).
```ts
class Token {
    constructor(
        public id: number,
        public val: string,
        public startLine: number,
        public startColumn: number,
        public endLine: number,
        public endColumn: number
    ){}
    clone(){
        return new Token(
            this.id,
            this.val,
            this.startLine,
            this.startColumn,
            this.endLine,
            this.endColumn
        );
    }
    toString(){
        return (jjtokenAlias[this.id] === null ? 
            `<${jjtokenNames[this.id]}>` :
            `"${jjtokenAlias[this.id]}"`) + `("${this.val}")`;
    }
}
```
The ```id``` is to identify what token it is, and ```val``` is the string matched from the input. The rest four variables are used to locate this token in the input, allows one to report more readable error messages.

To avoid creating tons of objects during the parsing process, the parser won't create a new token object when it reads a token, instead, it keeps the same object, and modifies its properties. So if you want to keep a token in your program, be sure to copy it using ```clone()```, otherwise it will be overwritten when next token is read.

### The parser
Since it's not common to create tons of parsers at once, parser objects are initialized using a closure:
```ts
interface Parser{
    init(/* arguments defined with %init */);
    accept(s: string);
    setLineTerminator(lt: LineTerm);
    getLineTerminator(): LineTerm;
    end();
    halt();
    on(ent: string, cb: (a1?, a2?, a3?) => any);
}
function createParser(): Parser { /* ... */ }
```
The name of the interface and function can be redefined using an option `className` in `%option`. For example, if `className = "MyParser"`, there will be `interface MyParser` and `function createMyParser(): MyParser`.

The `createParser()` only creates a closure, you need to call `init()` next to initialize the internal variables.

Use ```accept()``` to pass the input string to the parser, this string may be just part of the input, and successive calls to this function allows the parser to continue parsing, when the whole input is passed to the parser, call ```end()``` to tell the parser that end of file is reached. This allows the parser to parse input whose length is unknown, such as a socket. Here is an example of using the parser:
```ts
var parser = createParser();
parser.init();
parser.accept("5 + 89 -");
parser.accept("54 * (");
parser.accept("58 + 9 )");
parser.end();
```

The parser emits some events at certain circumstances. It also use events to handle errors. An event handler can be registered by ```on("[event name]", [callback])```. Here is a table for the events:

| Name| Callback | Description|
|:----|:------------------|:-----------|
|token|`(t: Token) => any`  |Emitted when a token is read|
|lexicalerror|`(c: string, line: number, column: number) => any`|Emitted when a lexical error occurs. `c` is the unexpected character, it will be an empty string if the unexpected character is end of file.|
|syntaxerror|`(msg: string, t: Token) => any`|Emitted when a syntax error occurs. Where `msg` is error message, contains what token is expected instead, and `t` is the unexpected token.|
|accept|`() => any`|Emitted when input is accepted.|

Call to `halt()` will stop the parser, no more input will be processed. This function is usually used in an error handler, because when an error is emitted, the parser just ignores it and continue parsing, which may results in tons of nonsense errors.

### Line terminator
A specified line terminator is necessary to generate a proper line information for every token. Call `setLineTermiator(lt: LineTerm)` or `getLineTermiator()` to set or get the line terminator, where `LineTerm` is an enumerate type:

|Name|Description|
|:---|:----------|
|`LineTerm.CR`|`\r`, used in Mac|
|`LineTerm.LF`|`\n`, used in \*nix|
|`LineTerm.CRLF`|`\r\n`, used in Windows|
|`LineTerm.NONE`|No line terminator, the input will be treated as a single line.|
|`LineTerm.AUTO`|*Default value*. Detect line terminator automatically. The line terminator will be set to one of the first three values that appears in the first place.|

## Javascript
The generated code for javascript is the same as typescript, with type annotations and interface declarations removed, and class defination replaced by a constructor defination.