import java.io.*;
import java.util.*;
import java_cup.runtime.Symbol;

class BashMain {
  public static void main(String[] args) throws Exception {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    StringBuilder buf = new StringBuilder();
    int forDepth = 0;

    while (true) {
      System.out.print(buf.length() == 0 ? "$ " : "> ");
      String line = br.readLine();
      if (line == null) break;


      String lineWithNewLine = line + "\n";
      buf.append(lineWithNewLine);

      Yylex probe = new Yylex(new StringReader(lineWithNewLine));
      // check  in string for REPL
      while(true){
        Symbol t = probe.next_token();
        if(t.sym == sym.FOR) forDepth++;
        if(t.sym == sym.DONE) forDepth--;
        if(t.sym == sym.EOF) break;
      }
      boolean inString = (probe.state() == Yylex.STRING) ;
      if(inString || forDepth > 0){
        continue;
      }

      Yylex lexer = new Yylex(new StringReader(buf.toString()));
      buf.setLength(0);
      parser p = new parser(lexer);

      Symbol res = p.parse();
      ArrayList<parser.Statement> program =
          (ArrayList<parser.Statement>) res.value;

      for (parser.Statement s : program) {
        s.exec();
      }
    }
  }
}

