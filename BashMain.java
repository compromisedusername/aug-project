import java.io.*;
import java.util.*;
import java_cup.runtime.Symbol;

class BashMain {
  public static void main(String[] args) throws Exception {

    if (args.length > 0) {
      BufferedReader fr = new BufferedReader(new FileReader(args[0]));
      StringBuilder buf = new StringBuilder();

      String actualTest = "";
      String prevTest = "";
      int counter = 0;
      while (true) {
        String line = fr.readLine();
        if (line == null) break;

        if (line.startsWith("-e")) {
          String expected = line.substring(2);
          if (expected.startsWith(" ")) expected = expected.substring(1);

          StringBuilder out = new StringBuilder();
          for (int i = 0; i < expected.length(); i++) {
            char c = expected.charAt(i);
            if (c == '\\' && i + 1 < expected.length() && expected.charAt(i + 1) == 'n') {
              out.append('\n');
              i++;
            } else {
              out.append(c);
            }
          }

          System.out.println("\nEXPECTED OUTPUT:\n");
          System.out.print(out.toString());
          System.out.println("\n\n-----------NEXT TEST [ "+ actualTest +" NO." + counter +" ]-----------\n");
          System.out.println("\nACTUAL OUTPUT:");
          if (out.length() > 0 && out.charAt(out.length() - 1) != '\n') System.out.print("\n");
          counter++;
          buf.append("rmall;");
          continue;
        }else if(line.startsWith("-")) {
          prevTest = actualTest;
          actualTest = line;
          if(actualTest != prevTest){
             counter = 1;
           }
          System.out.println("\n\n----------- TEST [ "+ actualTest +" NO." + counter++ +" ]-----------\n");
          System.out.println("\nACTUAL OUTPUT:\n");
          line += "rmall\n";
          continue;
        }

        int forDepth = 0;
        int substDepth = 0;

        String lineWithNewLine = line + "\n";
        buf.append(lineWithNewLine);

        Yylex probe = new Yylex(new StringReader(buf.toString()));
        while (true) {
          Symbol t = probe.next_token();
          if (t.sym == sym.FOR) forDepth++;
          if (t.sym == sym.DONE) forDepth--;
          if (t.sym == sym.DOLLAR_LPAREN) substDepth++;
          if (t.sym == sym.RPAREN) substDepth--;
          if (t.sym == sym.EOF) break;
        }

        boolean inString = (probe.state() == Yylex.STRING);
        if (inString || forDepth > 0 || substDepth > 0) {
          continue;
        }

        Yylex lexer = new Yylex(new StringReader(buf.toString()));
        buf.setLength(0);
        parser p = new parser(lexer);

        Symbol res = p.parse();
        ArrayList<parser.Statement> program = (ArrayList<parser.Statement>) res.value;

        for (parser.Statement s : program) {
          s.exec();
        }
      }

      fr.close();
    }

    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    StringBuilder buf = new StringBuilder();

    while (true) {
      int forDepth = 0;
      int substDepth = 0;

      System.out.print(buf.length() == 0 ? "$ " : "> ");
      String line = br.readLine();
      if (line == null) break;

      // w REPL też możesz wpisać -e i nie ma tego parsować
      if (line.startsWith("-e")) {
        String expected = line.substring(2);
        if (expected.startsWith(" ")) expected = expected.substring(1);

        StringBuilder out = new StringBuilder();
        for (int i = 0; i < expected.length(); i++) {
          char c = expected.charAt(i);
          if (c == '\\' && i + 1 < expected.length() && expected.charAt(i + 1) == 'n') {
            out.append('\n');
            i++;
          } else {
            out.append(c);
          }
        }

        System.out.println("EXPECTED OUTPUT:");
        System.out.print(out.toString());
        if (out.length() > 0 && out.charAt(out.length() - 1) != '\n') System.out.print("\n");
        continue;
      }

      String lineWithNewLine = line + "\n";
      buf.append(lineWithNewLine);

      Yylex probe = new Yylex(new StringReader(buf.toString()));
      // check in string for REPL
      while (true) {
        Symbol t = probe.next_token();
        if (t.sym == sym.FOR) forDepth++;
        if (t.sym == sym.DONE) forDepth--;
        if (t.sym == sym.DOLLAR_LPAREN) substDepth++;
        if (t.sym == sym.RPAREN) substDepth--;
        if (t.sym == sym.EOF) break;
      }
      boolean inString = (probe.state() == Yylex.STRING);
      if (inString || forDepth > 0 || substDepth > 0) {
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

