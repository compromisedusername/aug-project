import java.io.InputStreamReader;

class BashMain {
	public static void main(String[] args) throws Exception {
		parser p = new parser(new Yylex(new InputStreamReader(System.in)));
		p.parse();
	}
}
