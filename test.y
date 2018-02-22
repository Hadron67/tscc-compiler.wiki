%output "javascript"
%lex {
	< [' ', '\n', '\r']+ >: [='']
    
    < NUM: ['0'-'9']+ >: { $$ = $token.val; }
    < BRA: '[' >
    < KET: ']' >
    < COMMA: ',' >
}
%%
start: '[' array ']';
array: nonEmptyArray |;
nonEmptyArray: 
	nonEmptyArray ',' n = <NUM> { console.log("I saw a number " + n); }
|	n = <NUM> { console.log("I saw a number " + n); }
;
%%

var parser = createParser();
parser.on('lexicalerror', function(chr, line, column){
    console.log(`lexical error at line ${line}, column ${column}`);
    parser.halt();
});
parser.on('syntaxerror', function(msg, token){
    console.log(`syntax error at line ${token.startLine + 1}, column ${token.startColumn + 1}: ${msg}`);
    parser.halt();
});
parser.init();
parser.accept(process.argv[2]);
parser.end();