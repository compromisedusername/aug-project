
import java_cup.runtime.*;
import java.util.*;
import java.util.function.Function;

%%

%class Yylex
%cup
%line
%column

%{
    public int state(){
      return yystate();
    }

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
%x AFTER_ASSIGN
%x AFTER_ERROR
%x AFTER_FOR

%%

/* -- separators -- */
";" {return new Symbol(sym.SEMI);}
\r?\n {return new Symbol(sym.NEWLINE);}

/* -- redirs -- */
">>" {return new Symbol(sym.REDIR_APPEND);}
">" {return new Symbol(sym.REDIR);}

/* -- commands -- */
"echo" {return new Symbol(sym.ECHO);}
"rmall" {return new Symbol(sym.RMALL);}
"cat" {return new Symbol(sym.CAT);}
"wc" {return new Symbol(sym.WC);}
"ls" {return new Symbol(sym.LS);}
/* R4 */
"|" {return new Symbol(sym.PIPE);}
"grep" {return new Symbol(sym.GREP);}

/* -- operators -- */
"&&" {return new Symbol(sym.AND);}
"||" {return new Symbol(sym.OR);}
"=" {return new Symbol(sym.ASSIGN);}

"for" {return new Symbol(sym.FOR);}
"do" {return new Symbol(sym.DO);}
"done" {return new Symbol(sym.DONE);}
"in" {return new Symbol(sym.IN);}



"\$\(" {return new Symbol(sym.DOLLAR_LPAREN);}
"\)" {return new Symbol(sym.RPAREN);}

<YYINITIAL>[a-zA-Z1-9]+[._-]*= {
  String t = yytext();
  String name = t.substring(0, t.length()-1);
  yybegin(AFTER_ASSIGN);
  return new Symbol(sym.ASSIGN, name);
}

\$[a-zA-Z1-9]+[._-]* {
  String t = yytext();
  String name = t.substring(1, t.length());
  return new Symbol(sym.VAR, name);
}

/* --word--  */
[0-9A-Za-z._-]+ { return new Symbol(sym.WORD, yytext());}

/* --whitespaces -- */
[ \t\r\f]+ { /* empty */}


<AFTER_ERROR>[^;\n]+ { /* empty */ }
<AFTER_ERROR>";" {yybegin(YYINITIAL); return new Symbol(sym.SEMI);}
<AFTER_ERROR>\n {yybegin(YYINITIAL); return new Symbol(sym.SEMI);}

<AFTER_ASSIGN>[ \t\r\f]+ {
  yybegin(AFTER_ERROR);
System.err.println("Error: whitespace after assign!");
  return new Symbol(sym.ERROR);
}
<AFTER_ASSIGN>\" {sb.setLength(0); yybegin(STRING);}
<AFTER_ASSIGN>(\\[0-9A-Za-z._-]+)+ {
  yybegin(YYINITIAL);
return new Symbol(sym.WORD, unescapedWord(yytext())); }
<AFTER_ASSIGN>"\$\(" { yybegin(YYINITIAL); return new Symbol(sym.DOLLAR_LPAREN);}


<AFTER_ASSIGN>"$?" {
  yybegin(YYINITIAL);
return new Symbol(sym.LAST_STATUS_CODE);}

<AFTER_ASSIGN>[0-9A-Za-z._-]+ {
  yybegin(YYINITIAL);
return new Symbol(sym.WORD, yytext());}

<AFTER_ASSIGN>\$[a-zA-Z1-9]+[._-]* {
  yybegin(YYINITIAL);
  String t = yytext();
  String name = t.substring(1, t.length());
  return new Symbol(sym.VAR, name);
}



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








