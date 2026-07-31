#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <unordered_map>
#include <algorithm>
#include <cctype>

using namespace std;

class MinkRuntime {
private:

    unordered_map<string, string> variables;

    static string trim(string s) {

        while (!s.empty() &&
               isspace((unsigned char)s.front()))
            s.erase(s.begin());

        while (!s.empty() &&
               isspace((unsigned char)s.back()))
            s.pop_back();

        return s;
    }

    static string lower(string s) {

        transform(
            s.begin(),
            s.end(),
            s.begin(),
            [](unsigned char c) {
                return tolower(c);
            }
        );

        return s;
    }

    string resolve(string value) {

        value = trim(value);

        if (value.size() >= 2 &&
            value.front() == '"' &&
            value.back() == '"') {

            return value.substr(
                1,
                value.size() - 2
            );
        }

        auto it = variables.find(value);

        if (it != variables.end())
            return it->second;

        return value;
    }

    bool number(
        const string& s,
        double& result
    ) {

        try {

            size_t pos;

            result = stod(
                s,
                &pos
            );

            return pos == s.size();

        } catch (...) {

            return false;
        }
    }

    bool condition(
        string expression
    ) {

        expression = trim(
            expression
        );

        string l = lower(
            expression
        );

        if (l.rfind("if ", 0) == 0)
            expression = trim(
                expression.substr(3)
            );

        else if (
            l.rfind("while ", 0) == 0
        )
            expression = trim(
                expression.substr(6)
            );

        vector<string> operators = {
            " is greater than or equal to ",
            " is less than or equal to ",
            " is greater than ",
            " is less than ",
            " is not equal to ",
            " is equal to ",
            " equals ",
            " is not "
        };

        string low = lower(
            expression
        );

        for (
            const string& op :
            operators
        ) {

            size_t p = low.find(
                op
            );

            if (p == string::npos)
                continue;

            string left =
                resolve(
                    expression.substr(
                        0,
                        p
                    )
                );

            string right =
                resolve(
                    expression.substr(
                        p + op.size()
                    )
                );

            double a, b;

            bool na = number(
                left,
                a
            );

            bool nb = number(
                right,
                b
            );

            string operation =
                trim(op);

            if (
                na &&
                nb
            ) {

                if (
                    operation ==
                    "is greater than"
                )
                    return a > b;

                if (
                    operation ==
                    "is less than"
                )
                    return a < b;

                if (
                    operation ==
                    "is greater than or equal to"
                )
                    return a >= b;

                if (
                    operation ==
                    "is less than or equal to"
                )
                    return a <= b;

                if (
                    operation ==
                    "is equal to" ||
                    operation ==
                    "equals"
                )
                    return a == b;

                if (
                    operation ==
                    "is not equal to" ||
                    operation ==
                    "is not"
                )
                    return a != b;
            }

            else {

                if (
                    operation ==
                    "is equal to" ||
                    operation ==
                    "equals"
                )
                    return left == right;

                if (
                    operation ==
                    "is not equal to" ||
                    operation ==
                    "is not"
                )
                    return left != right;
            }
        }

        return false;
    }

    int findEnd(
        const vector<string>& lines,
        int start
    ) {

        int depth = 0;

        for (
            int i = start;
            i < (int)lines.size();
            i++
        ) {

            string line =
                lower(
                    trim(
                        lines[i]
                    )
                );

            if (
                line.rfind("if ", 0) == 0 ||
                line.rfind("while ", 0) == 0 ||
                line.rfind("repeat ", 0) == 0
            )
                depth++;

            else if (
                line == "end"
            ) {

                depth--;

                if (depth == 0)
                    return i;
            }
        }

        return lines.size();
    }

    void execute(
        const vector<string>& lines,
        int start,
        int end
    ) {

        for (
            int i = start;
            i < end;
            i++
        ) {

            string line =
                trim(
                    lines[i]
                );

            if (line.empty())
                continue;

            string low =
                lower(line);

            if (
                low == "end" ||
                low == "else"
            )
                return;

            if (
                low.rfind("say ", 0) == 0
            ) {

                cout <<
                    resolve(
                        line.substr(4)
                    )
                    << '\n';

                continue;
            }

            if (
                low.rfind("set ", 0) == 0
            ) {

                string rest =
                    line.substr(4);

                size_t p =
                    lower(rest).find(
                        " to "
                    );

                if (
                    p != string::npos
                ) {

                    string name =
                        trim(
                            rest.substr(
                                0,
                                p
                            )
                        );

                    string value =
                        resolve(
                            rest.substr(
                                p + 4
                            )
                        );

                    variables[name] =
                        value;
                }

                continue;
            }

            if (
                low.rfind("add ", 0) == 0
            ) {

                string rest =
                    line.substr(4);

                size_t p =
                    lower(rest).find(
                        " to "
                    );

                if (
                    p != string::npos
                ) {

                    double amount;

                    string amountText =
                        resolve(
                            rest.substr(
                                0,
                                p
                            )
                        );

                    string name =
                        trim(
                            rest.substr(
                                p + 4
                            )
                        );

                    double current;

                    if (
                        number(
                            amountText,
                            amount
                        ) &&
                        number(
                            resolve(name),
                            current
                        )
                    ) {

                        current += amount;

                        ostringstream out;

                        out << current;

                        variables[name] =
                            out.str();
                    }
                }

                continue;
            }

            if (
                low.rfind("if ", 0) == 0
            ) {

                int blockEnd =
                    findEnd(
                        lines,
                        i
                    );

                bool yes =
                    condition(
                        line
                    );

                int elseLine = -1;

                for (
                    int j = i + 1;
                    j < blockEnd;
                    j++
                ) {

                    if (
                        lower(
                            trim(
                                lines[j]
                            )
                        ) == "else"
                    ) {

                        elseLine = j;

                        break;
                    }
                }

                if (yes) {

                    execute(
                        lines,
                        i + 1,
                        elseLine == -1
                            ? blockEnd
                            : elseLine
                    );

                } else if (
                    elseLine != -1
                ) {

                    execute(
                        lines,
                        elseLine + 1,
                        blockEnd
                    );
                }

                i = blockEnd;

                continue;
            }

            if (
                low.rfind("repeat ", 0) == 0
            ) {

                int blockEnd =
                    findEnd(
                        lines,
                        i
                    );

                string rest =
                    trim(
                        line.substr(7)
                    );

                size_t p =
                    lower(rest).find(
                        " times"
                    );

                if (
                    p != string::npos
                ) {

                    int count =
                        stoi(
                            resolve(
                                rest.substr(
                                    0,
                                    p
                                )
                            )
                        );

                    for (
                        int n = 0;
                        n < count;
                        n++
                    ) {

                        execute(
                            lines,
                            i + 1,
                            blockEnd
                        );
                    }
                }

                i = blockEnd;

                continue;
            }

            if (
                low.rfind("while ", 0) == 0
            ) {

                int blockEnd =
                    findEnd(
                        lines,
                        i
                    );

                int safety = 0;

                while (
                    condition(line) &&
                    safety++ < 100000
                ) {

                    execute(
                        lines,
                        i + 1,
                        blockEnd
                    );
                }

                i = blockEnd;

                continue;
            }

            cerr <<
                "Mink error: unknown command: "
                << line
                << '\n';
        }
    }

public:

    int run(
        const string& file
    ) {

        ifstream input(
            file
        );

        if (!input) {

            cerr <<
                "Mink error: file not found: "
                << file
                << '\n';

            return 1;
        }

        vector<string> lines;

        string line;

        while (
            getline(
                input,
                line
            )
        )
            lines.push_back(
                line
            );

        execute(
            lines,
            0,
            lines.size()
        );

        return 0;
    }
};


int main(
    int argc,
    char** argv
) {

    if (
        argc < 2
    ) {

        cout <<
            "Mink Programming Language\n";

        cout <<
            "Usage: mink <program.mink>\n";

        return 0;
    }

    MinkRuntime mink;

    return mink.run(
        argv[1]
    );
}
