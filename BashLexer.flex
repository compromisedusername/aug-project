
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
    private String unescapedWord(String s){
    String u = "";
      for(int i = 0 ; i < s.length(); i++){
        char c = s.charAt(i);
        if(c == '\\' && i + 1 < s.length() ){
          u += s.charAt(i+1);
          i++;
        }else{
        u += s.charAt(i);
        }
      }
      return u;
    }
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
/* R4 */
"|" {return new Symbol(sym.PIPE);}
"grep" {return new Symbol(sym.GREP);}

/* -- operators -- */
"&&" {return new Symbol(sym.AND);}
"||" {return new Symbol(sym.OR);}

/* --word--  */
[0-9A-Za-z._-]+ { return new Symbol(sym.WORD, yytext());}

/* --whitespaces -- */
[ \t\r\f]+ { /* empty */}



/* STRING R1 */
<YYINITIAL>\" {sb.setLength(0); yybegin(STRING);}
<YYINITIAL>(\\[0-9A-Za-z._-]+)+ {return new Symbol(sym.WORD, unescapedWord(yytext())); }

/* string end */

<STRING>\" {
  yybegin(YYINITIAL);
  return new Symbol(sym.STRING, sb.toString());
}

<STRING>\\n {sb.append('\n');}
/* escape \" */
<STRING>\\[A-Za-z1-9.-] {sb.append(yytext());}
<STRING>\\\\ {sb.append('\\');}

<STRING>\\\" {sb.append('"');}


/* all but '"', '\' */
<STRING>[^\"\\]+ {sb.append(yytext());}


/* R2 */
"$?" {return new Symbol(sym.LAST_STATUS_CODE);}






