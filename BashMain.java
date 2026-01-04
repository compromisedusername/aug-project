import java.io.*;
import java.util.*;
import java_cup.runtime.Symbol;

class BashMain {
  public static void main(String[] args) throws Exception {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));

    while (true) {
      System.out.print("> ");
      String line = br.readLine();
      if (line == null) break;

      Yylex lexer = new Yylex(new StringReader(line + '\n'));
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

