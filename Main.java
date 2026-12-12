import org.antlr.v4.runtime.*;

import java.io.FileDescriptor;
import java.io.FileOutputStream;
import java.io.PrintStream;
import java.util.*;

/**
 * Phase 1 driver: lexical analysis.
 *
 *   java Main file.js     prints every token, then the lexical errors
 *
 * Phase 2 (parser) is the separate program ParserMain.
 */
public class Main {

    // Tokens that stand for a lexical error (see the lexer grammar).
    static String lexicalErrorMessage(String type, String text) {
        switch (type) {
            case "UNTERMINATED_SINGLE_STRING":
            case "UNTERMINATED_DOUBLE_STRING":
                return "Invalid or unexpected token (unterminated string literal)";
            case "UNTERMINATED_TEMPLATE":
                return "Invalid or unexpected token (unterminated template literal)";
            case "UNTERMINATED_COMMENT":
                return "Invalid or unexpected token (unterminated multi-line comment)";
            case "INVALID_HEX_LITERAL":
                return "Invalid or unexpected token (malformed hexadecimal literal)";
            case "INVALID_OCTAL_LITERAL":
                return "Invalid or unexpected token (malformed octal literal)";
            case "INVALID_BINARY_LITERAL":
                return "Invalid or unexpected token (malformed binary literal)";
            case "INVALID_EXPONENT":
                return "Invalid or unexpected token (malformed exponent)";
            case "INVALID_BIGINT":
                return "Invalid or unexpected token (invalid BigInt literal)";
            case "INVALID_NUMERIC_SEPARATOR":
                return "Invalid or unexpected token (misplaced numeric separator)";
            case "INVALID_NUMBER_SUFFIX":
                return "Invalid or unexpected token (identifier starts immediately after numeric literal)";
            case "ERROR_CHAR":
                return "Invalid or unexpected token (illegal character)";
            default:
                return type.startsWith("INVALID") || type.startsWith("UNTERMINATED")
                        ? "Invalid or unexpected token" : null;
        }
    }

    static final Set<String> CONTEXTUAL = new HashSet<>(
            Arrays.asList("ASYNC", "OF", "GET", "SET", "AS", "FROM", "TARGET"));

    /** Category shown in the "Type" column. */
    static String displayType(Vocabulary v, int type) {
        String name = v.getSymbolicName(type);
        String lit = v.getLiteralName(type);
        if (name == null) return "UNKNOWN";
        if (lit != null && lit.matches("'[a-z]+'") && !name.equals("NULL")) {
            return CONTEXTUAL.contains(name) ? "CONTEXTUAL_KEYWORD" : "RESERVED_KEYWORD";
        }
        return name;
    }

    static String show(String s) {
        return s.replace("\r", "\\r").replace("\n", "\\n");
    }

    public static void main(String[] args) throws Exception {
        System.setOut(new PrintStream(new FileOutputStream(FileDescriptor.out), true, "UTF-8"));

        String file = null;
        for (String a : args) file = a;
        if (file == null) {
            System.err.println("Usage: java Main <file.js>");
            System.exit(2);
        }

        JavaScriptLexer lexer = new JavaScriptLexer(CharStreams.fromFileName(file));
        lexer.removeErrorListeners();
        Vocabulary vocab = lexer.getVocabulary();

        List<String> lexErrors = new ArrayList<>();

        System.out.println("--- Tokens Found ---");
        for (Token t = lexer.nextToken(); t.getType() != Token.EOF; t = lexer.nextToken()) {
            String type = vocab.getSymbolicName(t.getType());
            String err = lexicalErrorMessage(type == null ? "" : type, t.getText());
            boolean comment = type != null && (type.equals("SINGLE_LINE_COMMENT")
                    || type.equals("MULTI_LINE_COMMENT") || type.equals("HASHBANG_COMMENT"));

            if (err != null) {
                lexErrors.add("Error at " + t.getLine() + ":" + t.getCharPositionInLine()
                        + " " + err + ": " + show(t.getText()));
                continue; // lexical error tokens are not fed to the parser
            }
            // Print default-channel tokens and comments (hidden channel);
            // line terminators are hidden and never printed.
            if (t.getChannel() == Token.DEFAULT_CHANNEL || comment) {
                System.out.println("Text:[" + show(t.getText()) + "] -> Type:" + displayType(vocab, t.getType())
                        + " (" + t.getLine() + ":" + t.getCharPositionInLine() + ")");
            }
        }
        System.out.println("--- Lexical Errors: " + lexErrors.size() + " ---");
        for (String e : lexErrors) System.out.println(e);

        System.exit(lexErrors.isEmpty() ? 0 : 1);
    }
}