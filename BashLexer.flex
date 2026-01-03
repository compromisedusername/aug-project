
import java_cup.runtime.*;
import java.util.*;
import java.util.function.Function;

%%

%class Yylex
%cup
%line
%column

%{
    StringBuilder sb = new StringBuilder();
%}

%x STRING

%%

/* -- separators -- */
";" {return new Symbol(sym.SEMI);}
"\n" {return new Symbol(sym.NEWLINE);}

/* -- redirs -- */
">>" {return new Symbol(sym.REDIR_APPEND);}
">" {return new Symbol(sym.REDIR);}

/* -- commands -- */
"echo" {return new Symbol(sym.ECHO);}
"cat" {return new Symbol(sym.CAT);}
"wc" {return new Symbol(sym.WC);}
"ls" {return new Symbol(sym.LS);}


/* --word-- (plik.txt, plik123 etc, ale nie plik/plik */
[0-9A-Za-z._-]+ { return new Symbol(sym.WORD, yytext());}

/* --whitespaces -- */
[ \t\r\f]+ { /* empty */}



/* STRING R1 */
<YYINITIAL>\" {sb.setLength(0); yybegin(STRING);}

/* string end */

<STRING>\" {
  yybegin(YYINITIAL);
  return new Symbol(sym.STRING, sb.toString());
}

/* escape \" */
<STRING>\\\\ {sb.append('\\');}

<STRING>\\\" {sb.append('"');}

<STRING>\\n {sb.append('\n');}

/* all but '"', '\' */
<STRING>[^\"\\]+ {sb.append(yytext());}







