#include <algorithm>
#include <cctype>
#include <cmath>
#include <fstream>
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>

using namespace std;

static const char* MINK_VERSION = "0.5.0";

enum class ValueType {
    Null,
    Number,
    String,
    Boolean
};

struct Value {
    ValueType type = ValueType::Null;
    double number = 0.0;
    string text;
    bool boolean = false;

    static Value Number(double v) {
        Value x;
        x.type = ValueType::Number;
        x.number = v;
        return x;
    }

    static Value String(const string& v) {
        Value x;
        x.type = ValueType::String;
        x.text = v;
        return x;
    }

    static Value Boolean(bool v) {
        Value x;
        x.type = ValueType::Boolean;
        x.boolean = v;
        return x;
    }

    static Value Null() {
        return Value{};
    }

    bool isNumber() const {
        return type == ValueType::Number;
    }

    double asNumber() const {
        if (type == ValueType::Number) return number;
        if (type == ValueType::Boolean) return boolean ? 1.0 : 0.0;
        if (type == ValueType::String) {
            size_t idx = 0;
            double v = stod(text, &idx);
            if (idx != text.size()) {
                throw runtime_error("Expected number, got: " + text);
            }
            return v;
        }
        throw runtime_error("Expected number");
    }

    bool truthy() const {
        switch (type) {
            case ValueType::Null: return false;
            case ValueType::Number: return number != 0.0;
            case ValueType::String: return !text.empty();
            case ValueType::Boolean: return boolean;
        }
        return false;
    }

    static string formatNumber(double v) {
        double rounded = round(v);
        if (fabs(v - rounded) < 1e-9) {
            return to_string((long long)rounded);
        }
        ostringstream out;
        out << v;
        return out.str();
    }

    string toString() const {
        switch (type) {
            case ValueType::Null: return "null";
            case ValueType::Number: return formatNumber(number);
            case ValueType::String: return text;
            case ValueType::Boolean: return boolean ? "true" : "false";
        }
        return "null";
    }
};

static string lowerCopy(string s) {
    transform(s.begin(), s.end(), s.begin(), [](unsigned char c) {
        return static_cast<char>(tolower(c));
    });
    return s;
}

static string trimCopy(const string& s) {
    size_t start = 0;
    while (start < s.size() && isspace((unsigned char)s[start])) start++;

    size_t end = s.size();
    while (end > start && isspace((unsigned char)s[end - 1])) end--;

    return s.substr(start, end - start);
}

static bool startsWithCI(const string& s, const string& prefix) {
    if (s.size() < prefix.size()) return false;
    return lowerCopy(s.substr(0, prefix.size())) == lowerCopy(prefix);
}

static bool endsWithCI(const string& s, const string& suffix) {
    if (s.size() < suffix.size()) return false;
    return lowerCopy(s.substr(s.size() - suffix.size())) == lowerCopy(suffix);
}

static bool containsExprChars(const string& s) {
    return s.find_first_of("+-*/()<>=") != string::npos;
}

static vector<string> splitLines(const string& source) {
    vector<string> lines;
    string current;
    for (char c : source) {
        if (c == '\r') continue;
        if (c == '\n') {
            lines.push_back(current);
            current.clear();
        } else {
            current.push_back(c);
        }
    }
    lines.push_back(current);
    return lines;
}

static int indentOf(const string& line) {
    int indent = 0;
    for (char c : line) {
        if (c == ' ') indent++;
        else if (c == '\t') indent += 4;
        else break;
    }
    return indent;
}

static string firstWord(const string& text) {
    string t = trimCopy(text);
    size_t p = 0;
    while (p < t.size() && !isspace((unsigned char)t[p])) p++;
    return t.substr(0, p);
}

struct ExprToken {
    enum class Type {
        End,
        Number,
        String,
        Identifier,
        Plus,
        Minus,
        Star,
        Slash,
        LParen,
        RParen
    };

    Type type = Type::End;
    string text;
    double number = 0.0;
};

class ExpressionParser {
    const string source;
    size_t pos = 0;
    vector<ExprToken> tokens;
    size_t current = 0;
    unordered_map<string, Value>& vars;
    bool allowBareWordLiteral = false;

    void tokenize() {
        while (pos < source.size()) {
            char c = source[pos];

            if (isspace((unsigned char)c)) {
                pos++;
                continue;
            }

            if (c == '"') {
                pos++;
                string value;
                while (pos < source.size() && source[pos] != '"') {
                    value.push_back(source[pos++]);
                }
                if (pos < source.size() && source[pos] == '"') pos++;
                tokens.push_back({ExprToken::Type::String, value, 0.0});
                continue;
            }

            if (isdigit((unsigned char)c) || (c == '.' && pos + 1 < source.size() && isdigit((unsigned char)source[pos + 1]))) {
                size_t start = pos;
                while (pos < source.size() && (isdigit((unsigned char)source[pos]) || source[pos] == '.')) pos++;
                string number = source.substr(start, pos - start);
                tokens.push_back({ExprToken::Type::Number, number, stod(number)});
                continue;
            }

            if (isalpha((unsigned char)c) || c == '_') {
                size_t start = pos;
                while (pos < source.size() && (isalnum((unsigned char)source[pos]) || source[pos] == '_')) pos++;
                tokens.push_back({ExprToken::Type::Identifier, source.substr(start, pos - start), 0.0});
                continue;
            }

            switch (c) {
                case '+': tokens.push_back({ExprToken::Type::Plus, "+", 0.0}); break;
                case '-': tokens.push_back({ExprToken::Type::Minus, "-", 0.0}); break;
                case '*': tokens.push_back({ExprToken::Type::Star, "*", 0.0}); break;
                case '/': tokens.push_back({ExprToken::Type::Slash, "/", 0.0}); break;
                case '(': tokens.push_back({ExprToken::Type::LParen, "(", 0.0}); break;
                case ')': tokens.push_back({ExprToken::Type::RParen, ")", 0.0}); break;
                default:
                    pos++;
                    continue;
            }
            pos++;
        }

        tokens.push_back({ExprToken::Type::End, "", 0.0});
    }

    const ExprToken& peek() const {
        return tokens[current];
    }

    const ExprToken& advance() {
        if (current < tokens.size()) current++;
        return tokens[current - 1];
    }

    bool match(ExprToken::Type type) {
        if (peek().type == type) {
            advance();
            return true;
        }
        return false;
    }

    Value parsePrimary() {
        if (match(ExprToken::Type::Number)) {
            const auto& t = tokens[current - 1];
            return Value::Number(t.number);
        }

        if (match(ExprToken::Type::String)) {
            const auto& t = tokens[current - 1];
            return Value::String(t.text);
        }

        if (match(ExprToken::Type::Identifier)) {
            string ident = tokens[current - 1].text;

            string low = lowerCopy(ident);
            if (low == "true") return Value::Boolean(true);
            if (low == "false") return Value::Boolean(false);
            if (low == "none" || low == "null") return Value::Null();

            auto it = vars.find(ident);
            if (it != vars.end()) return it->second;

            if (allowBareWordLiteral) return Value::String(ident);

            throw runtime_error("Unknown variable: " + ident);
        }

        if (match(ExprToken::Type::LParen)) {
            Value inner = parseExpression();
            if (!match(ExprToken::Type::RParen)) {
                throw runtime_error("Missing ')'");
            }
            return inner;
        }

        if (allowBareWordLiteral && peek().type == ExprToken::Type::End) {
            return Value::String("");
        }

        throw runtime_error("Invalid expression: " + source);
    }

    Value parseUnary() {
        if (match(ExprToken::Type::Minus)) {
            Value v = parseUnary();
            return Value::Number(-v.asNumber());
        }

        if (match(ExprToken::Type::Plus)) {
            return parseUnary();
        }

        return parsePrimary();
    }

    Value parseMulDiv() {
        Value left = parseUnary();

        while (true) {
            if (match(ExprToken::Type::Star)) {
                Value right = parseUnary();
                left = Value::Number(left.asNumber() * right.asNumber());
                continue;
            }

            if (match(ExprToken::Type::Slash)) {
                Value right = parseUnary();
                double divisor = right.asNumber();
                if (divisor == 0.0) throw runtime_error("Division by zero");
                left = Value::Number(left.asNumber() / divisor);
                continue;
            }

            break;
        }

        return left;
    }

    Value parseAddSub() {
        Value left = parseMulDiv();

        while (true) {
            if (match(ExprToken::Type::Plus)) {
                Value right = parseMulDiv();
                if (left.type == ValueType::String || right.type == ValueType::String) {
                    left = Value::String(left.toString() + right.toString());
                } else {
                    left = Value::Number(left.asNumber() + right.asNumber());
                }
                continue;
            }

            if (match(ExprToken::Type::Minus)) {
                Value right = parseMulDiv();
                left = Value::Number(left.asNumber() - right.asNumber());
                continue;
            }

            break;
        }

        return left;
    }

public:
    ExpressionParser(const string& src, unordered_map<string, Value>& variables, bool allowBare)
        : source(src), vars(variables), allowBareWordLiteral(allowBare) {
        tokenize();
    }

    Value parseExpression() {
        return parseAddSub();
    }
};

static Value evalExpression(const string& expr, unordered_map<string, Value>& vars, bool allowBareWordLiteral = false) {
    ExpressionParser parser(trimCopy(expr), vars, allowBareWordLiteral);
    return parser.parseExpression();
}

enum class CompareOp {
    Greater,
    Less,
    Equal,
    GreaterEqual,
    LessEqual,
    NotEqual
};

static bool compareValues(const Value& a, const Value& b, CompareOp op) {
    auto eq = [&]() -> bool {
        if (a.type == ValueType::Number && b.type == ValueType::Number) {
            return fabs(a.number - b.number) < 1e-9;
        }
        return a.toString() == b.toString();
    };

    auto num = [&]() -> pair<double, double> {
        return {a.asNumber(), b.asNumber()};
    };

    switch (op) {
        case CompareOp::Equal: return eq();
        case CompareOp::NotEqual: return !eq();
        case CompareOp::Greater: {
            auto [x, y] = num();
            return x > y;
        }
        case CompareOp::Less: {
            auto [x, y] = num();
            return x < y;
        }
        case CompareOp::GreaterEqual: {
            auto [x, y] = num();
            return x >= y;
        }
        case CompareOp::LessEqual: {
            auto [x, y] = num();
            return x <= y;
        }
    }

    return false;
}

static bool evalCondition(const string& raw, unordered_map<string, Value>& vars) {
    string expr = trimCopy(raw);
    string low = lowerCopy(expr);

    struct Rule {
        string needle;
        CompareOp op;
    };

    const vector<Rule> rules = {
        {" is greater than ", CompareOp::Greater},
        {" is less than ", CompareOp::Less},
        {" is equal to ", CompareOp::Equal},
        {" is greater or equal to ", CompareOp::GreaterEqual},
        {" is less or equal to ", CompareOp::LessEqual},
        {" is not equal to ", CompareOp::NotEqual},
        {" >= ", CompareOp::GreaterEqual},
        {" <= ", CompareOp::LessEqual},
        {" == ", CompareOp::Equal},
        {" != ", CompareOp::NotEqual},
        {" > ", CompareOp::Greater},
        {" < ", CompareOp::Less},
        {" = ", CompareOp::Equal},
    };

    for (const auto& rule : rules) {
        size_t pos = low.find(rule.needle);
        if (pos != string::npos) {
            string lhs = trimCopy(expr.substr(0, pos));
            string rhs = trimCopy(expr.substr(pos + rule.needle.size()));
            Value left = evalExpression(lhs, vars, false);
            Value right = evalExpression(rhs, vars, false);
            return compareValues(left, right, rule.op);
        }
    }

    Value v = evalExpression(expr, vars, false);
    return v.truthy();
}

struct IfSpan {
    size_t elseIndex = string::npos;
    size_t endIndex = string::npos;
};

static IfSpan findIfSpan(const vector<string>& lines, size_t start, int indent) {
    IfSpan span;
    for (size_t i = start + 1; i < lines.size(); ++i) {
        string raw = lines[i];
        string text = trimCopy(raw);
        if (text.empty() || text[0] == '#') continue;

        int currentIndent = indentOf(raw);
        if (currentIndent < indent) break;
        if (currentIndent > indent) continue;

        string low = lowerCopy(text);
        if (low == "else" || low == "else:") {
            span.elseIndex = i;
            continue;
        }
        if (low == "end" || low == "end:") {
            span.endIndex = i;
            break;
        }
    }

    if (span.endIndex == string::npos) {
        throw runtime_error("Missing End");
    }

    return span;
}

static size_t findEnd(const vector<string>& lines, size_t start, int indent) {
    for (size_t i = start + 1; i < lines.size(); ++i) {
        string raw = lines[i];
        string text = trimCopy(raw);
        if (text.empty() || text[0] == '#') continue;

        int currentIndent = indentOf(raw);
        if (currentIndent < indent) break;
        if (currentIndent > indent) continue;

        string low = lowerCopy(text);
        if (low == "end" || low == "end:") return i;
    }

    throw runtime_error("Missing End");
}

class Interpreter {
    unordered_map<string, Value> vars;

    void runSay(const string& text) {
        string expr = trimCopy(text.substr(3));
        if (expr.empty()) {
            cout << '\n';
            return;
        }

        string low = lowerCopy(expr);

        bool treatAsExpression = false;
        if (expr.size() >= 2 && ((expr.front() == '"' && expr.back() == '"') || (expr.front() == '\'' && expr.back() == '\''))) {
            treatAsExpression = true;
        } else if (expr.find_first_of("+-*/()<>=") != string::npos) {
            treatAsExpression = true;
        } else if (low == "true" || low == "false" || low == "none" || low == "null") {
            treatAsExpression = true;
        } else if (expr.find_first_of(" \t") == string::npos && vars.find(expr) != vars.end()) {
            treatAsExpression = true;
        }

        Value v;
        if (treatAsExpression) {
            v = evalExpression(expr, vars, true);
        } else {
            v = Value::String(expr);
        }

        cout << v.toString() << '\n';
    }

    void runSet(const string& text) {
        string low = lowerCopy(text);
        size_t toPos = low.find(" to ");
        if (toPos == string::npos || toPos < 4) {
            throw runtime_error("Set expects 'to'");
        }

        string name = trimCopy(text.substr(4, toPos - 4));
        string valueText = trimCopy(text.substr(toPos + 4));

        vars[name] = evalExpression(valueText, vars, false);
    }

    void runAdd(const string& text) {
        string low = lowerCopy(text);
        size_t toPos = low.find(" to ");
        if (toPos == string::npos || toPos < 4) {
            throw runtime_error("Add expects 'to'");
        }

        string valueText = trimCopy(text.substr(4, toPos - 4));
        string name = trimCopy(text.substr(toPos + 4));

        Value current = vars.count(name) ? vars[name] : Value::Number(0);
        Value amount = evalExpression(valueText, vars, false);
        vars[name] = Value::Number(current.asNumber() + amount.asNumber());
    }

    void runSubtract(const string& text) {
        string low = lowerCopy(text);
        size_t fromPos = low.find(" from ");
        if (fromPos == string::npos || fromPos < 9) {
            throw runtime_error("Subtract expects 'from'");
        }

        string valueText = trimCopy(text.substr(9, fromPos - 9));
        string name = trimCopy(text.substr(fromPos + 6));

        if (!vars.count(name)) {
            throw runtime_error("Unknown variable: " + name);
        }

        Value amount = evalExpression(valueText, vars, false);
        vars[name] = Value::Number(vars[name].asNumber() - amount.asNumber());
    }

    void runMultiply(const string& text) {
        string low = lowerCopy(text);
        size_t byPos = low.find(" by ");
        if (byPos == string::npos || byPos < 9) {
            throw runtime_error("Multiply expects 'by'");
        }

        string valueText = trimCopy(text.substr(9, byPos - 9));
        string name = trimCopy(text.substr(byPos + 4));

        if (!vars.count(name)) {
            throw runtime_error("Unknown variable: " + name);
        }

        Value amount = evalExpression(valueText, vars, false);
        vars[name] = Value::Number(vars[name].asNumber() * amount.asNumber());
    }

    void runDivide(const string& text) {
        string low = lowerCopy(text);
        size_t byPos = low.find(" by ");
        if (byPos == string::npos || byPos < 7) {
            throw runtime_error("Divide expects 'by'");
        }

        string valueText = trimCopy(text.substr(7, byPos - 7));
        string name = trimCopy(text.substr(byPos + 4));

        if (!vars.count(name)) {
            throw runtime_error("Unknown variable: " + name);
        }

        Value amount = evalExpression(valueText, vars, false);
        double divisor = amount.asNumber();
        if (divisor == 0.0) {
            throw runtime_error("Division by zero");
        }
        vars[name] = Value::Number(vars[name].asNumber() / divisor);
    }

    void executeRange(const vector<string>& lines, size_t begin, size_t end, int indent) {
        for (size_t i = begin; i < end; ) {
            string raw = lines[i];
            string text = trimCopy(raw);

            if (text.empty() || text[0] == '#') {
                i++;
                continue;
            }

            int currentIndent = indentOf(raw);
            if (currentIndent < indent) {
                return;
            }
            if (currentIndent > indent) {
                i++;
                continue;
            }

            string low = lowerCopy(text);

            if (low == "end" || low == "end:" || low == "else" || low == "else:") {
                return;
            }

            if (startsWithCI(low, "say ")) {
                runSay(text);
                i++;
                continue;
            }

            if (startsWithCI(low, "set ")) {
                runSet(text);
                i++;
                continue;
            }

            if (startsWithCI(low, "add ")) {
                runAdd(text);
                i++;
                continue;
            }

            if (startsWithCI(low, "subtract ")) {
                runSubtract(text);
                i++;
                continue;
            }

            if (startsWithCI(low, "multiply ")) {
                runMultiply(text);
                i++;
                continue;
            }

            if (startsWithCI(low, "divide ")) {
                runDivide(text);
                i++;
                continue;
            }

            if (startsWithCI(low, "if ")) {
                string cond = trimCopy(text.substr(3));
                IfSpan span = findIfSpan(lines, i, indent);
                bool ok = evalCondition(cond, vars);

                if (ok) {
                    size_t bodyEnd = span.elseIndex == string::npos ? span.endIndex : span.elseIndex;
                    executeRange(lines, i + 1, bodyEnd, indent + 4);
                } else if (span.elseIndex != string::npos) {
                    executeRange(lines, span.elseIndex + 1, span.endIndex, indent + 4);
                }

                i = span.endIndex + 1;
                continue;
            }

            if (startsWithCI(low, "while ")) {
                string cond = trimCopy(text.substr(6));
                size_t endIndex = findEnd(lines, i, indent);

                while (evalCondition(cond, vars)) {
                    executeRange(lines, i + 1, endIndex, indent + 4);
                }

                i = endIndex + 1;
                continue;
            }

            if (startsWithCI(low, "repeat ")) {
                string rest = trimCopy(text.substr(7));
                string lowRest = lowerCopy(rest);

                if (endsWithCI(lowRest, "times")) {
                    rest = trimCopy(rest.substr(0, rest.size() - 5));
                } else if (endsWithCI(lowRest, "time")) {
                    rest = trimCopy(rest.substr(0, rest.size() - 4));
                }

                size_t endIndex = findEnd(lines, i, indent);
                long long count = llround(evalExpression(rest, vars, false).asNumber());
                if (count < 0) count = 0;

                for (long long n = 0; n < count; ++n) {
                    executeRange(lines, i + 1, endIndex, indent + 4);
                }

                i = endIndex + 1;
                continue;
            }

            cerr << "Mink parser error: Unknown statement: " << firstWord(text) << '\n';
            i++;
        }
    }

public:
    int run(const string& source) {
        vector<string> lines = splitLines(source);
        executeRange(lines, 0, lines.size(), 0);
        return 0;
    }
};

static string readFile(const string& path) {
    ifstream file(path);
    if (!file) {
        throw runtime_error("file not found: " + path);
    }
    stringstream buffer;
    buffer << file.rdbuf();
    return buffer.str();
}

static void printHelp() {
    cout
        << "Mink "
        << MINK_VERSION
        << '\n'
        << "Mink Programming Language\n"
        << "\n"
        << "Usage:\n"
        << "  mink                       Start the Mink interactive console\n"
        << "  mink <file>.mink           Run a Mink program\n"
        << "  mink -c \"<code>\"            Execute Mink code directly\n"
        << "  mink --code \"<code>\"        Execute Mink code directly\n"
        << "  mink --version             Show Mink version\n"
        << "  mink --help                Show this help\n"
        << "\n"
        << "Examples:\n"
        << "  mink examples/hello.mink\n"
        << "  mink -c \"Say \\\"hello\\\"\"\n"
        << "  mink --version\n"
        << "  mink --help\n";
}

static void printVersion() {
    cout << "Mink " << MINK_VERSION << '\n';
}

static int runSource(const string& source) {
    try {
        Interpreter interpreter;
        return interpreter.run(source);
    } catch (const exception& error) {
        cerr << "Mink error: " << error.what() << '\n';
        return 1;
    }
}

static int runFile(const string& filename) {
    try {
        return runSource(readFile(filename));
    } catch (const exception& error) {
        cerr << "Mink error: " << error.what() << '\n';
        return 1;
    }
}

static void repl() {
    cout << "Mink " << MINK_VERSION << '\n';
    cout << "Interactive console\n";
    cout << "Type 'exit' or 'quit' to leave.\n\n";

    string line;
    while (true) {
        cout << ">>> ";
        if (!getline(cin, line)) {
            cout << '\n';
            break;
        }

        string trimmed = trimCopy(line);
        if (trimmed.empty()) continue;

        string low = lowerCopy(trimmed);
        if (low == "exit" || low == "quit") break;

        runSource(line);
    }
}

int main(int argc, char** argv) {
    try {
        if (argc < 2) {
            repl();
            return 0;
        }

        string argument = argv[1];

        if (argument == "--help" || argument == "-h" || argument == "help") {
            printHelp();
            return 0;
        }

        if (argument == "--version" || argument == "-v" || argument == "version") {
            printVersion();
            return 0;
        }

        if (argument == "-c" || argument == "--code") {
            if (argc < 3) {
                cerr << "Mink error: missing code\n";
                return 1;
            }
            return runSource(argv[2]);
        }

        return runFile(argument);

    } catch (const exception& error) {
        cerr << "Mink error: " << error.what() << '\n';
        return 1;
    }
}
