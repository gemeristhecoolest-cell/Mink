#include "value.hpp"

#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <unordered_map>
#include <vector>
#include <cmath>

class MinkRuntime {

private:

    std::unordered_map<
        std::string,
        MinkValue
    > variables;

    std::string trim(
        std::string text
    ) {

        size_t start =
            text.find_first_not_of(
                " \t\r\n"
            );

        if (
            start == std::string::npos
        ) {

            return "";
        }

        size_t end =
            text.find_last_not_of(
                " \t\r\n"
            );

        return text.substr(
            start,
            end - start + 1
        );
    }

    bool isNumber(
        const std::string& text
    ) {

        if (
            text.empty()
        ) {

            return false;
        }

        size_t start = 0;

        if (
            text[0] == '-'
        ) {

            start = 1;
        }

        bool dot = false;

        for (
            size_t i = start;
            i < text.size();
            i++
        ) {

            if (
                text[i] == '.'
            ) {

                if (dot)
                    return false;

                dot = true;

                continue;
            }

            if (
                !std::isdigit(
                    text[i]
                )
            ) {

                return false;
            }
        }

        return true;
    }

    MinkValue evaluate(
        std::string expression
    ) {

        expression =
            trim(expression);

        // String

        if (
            expression.size() >= 2 &&
            expression.front() == '"' &&
            expression.back() == '"'
        ) {

            return MinkValue(
                expression.substr(
                    1,
                    expression.size() - 2
                )
            );
        }

        // Boolean

        if (
            expression == "true"
        ) {

            return MinkValue(true);
        }

        if (
            expression == "false"
        ) {

            return MinkValue(false);
        }

        // None

        if (
            expression == "none"
        ) {

            return MinkValue();
        }

        // Integer / float

        if (
            isNumber(expression)
        ) {

            if (
                expression.find(
                    '.'
                ) != std::string::npos
            ) {

                return MinkValue(
                    std::stod(
                        expression
                    )
                );
            }

            return MinkValue(
                std::stoll(
                    expression
                )
            );
        }

        // Variable

        auto it =
            variables.find(
                expression
            );

        if (
            it != variables.end()
        ) {

            return it->second;
        }

        // Simple addition

        size_t plus =
            expression.find(
                '+'
            );

        if (
            plus != std::string::npos
        ) {

            MinkValue left =
                evaluate(
                    expression.substr(
                        0,
                        plus
                    )
                );

            MinkValue right =
                evaluate(
                    expression.substr(
                        plus + 1
                    )
                );

            if (
                left.isNumber() &&
                right.isNumber()
            ) {

                if (
                    left.getType()
                    == MinkValue::Type::FLOAT ||
                    right.getType()
                    == MinkValue::Type::FLOAT
                ) {

                    return MinkValue(
                        left.asFloat()
                        +
                        right.asFloat()
                    );
                }

                return MinkValue(
                    left.asInteger()
                    +
                    right.asInteger()
                );
            }

            return MinkValue(
                left.toString()
                +
                right.toString()
            );
        }

        return MinkValue(
            expression
        );
    }

public:

    void executeLine(
        std::string line
    ) {

        line =
            trim(line);

        if (
            line.empty()
        )
            return;

        if (
            line[0] == '#'
        )
            return;

        // SAY

        if (
            line.rfind(
                "say ",
                0
            ) == 0
        ) {

            MinkValue value =
                evaluate(
                    line.substr(4)
                );

            std::cout
                << value.toString()
                << std::endl;

            return;
        }

        // SET

        if (
            line.rfind(
                "set ",
                0
            ) == 0
        ) {

            size_t to =
                line.find(
                    " to "
                );

            if (
                to != std::string::npos
            ) {

                std::string name =
                    trim(
                        line.substr(
                            4,
                            to - 4
                        )
                    );

                std::string expression =
                    line.substr(
                        to + 4
                    );

                variables[name] =
                    evaluate(
                        expression
                    );

                return;
            }
        }

        // ADD

        if (
            line.rfind(
                "add ",
                0
            ) == 0
        ) {

            size_t to =
                line.find(
                    " to "
                );

            if (
                to != std::string::npos
            ) {

                MinkValue amount =
                    evaluate(
                        line.substr(
                            4,
                            to - 4
                        )
                    );

                std::string name =
                    trim(
                        line.substr(
                            to + 4
                        )
                    );

                MinkValue current =
                    variables[name];

                variables[name] =
                    MinkValue(
                        current.asFloat()
                        +
                        amount.asFloat()
                    );

                return;
            }
        }

        std::cerr
            << "Mink error: "
            << "Unknown command: "
            << line
            << std::endl;
    }

    void executeFile(
        const std::string& filename
    ) {

        std::ifstream file(
            filename
        );

        if (!file) {

            std::cerr
                << "Mink error: "
                << "File not found: "
                << filename
                << std::endl;

            return;
        }

        std::string line;

        while (
            std::getline(
                file,
                line
            )
        ) {

            executeLine(
                line
            );
        }
    }

    void console() {

        std::cout
            << "Mink Native 0.9"
            << std::endl;

        std::cout
            << "No Python."
            << std::endl;

        std::cout
            << "Type exit to quit."
            << std::endl;

        std::string line;

        while (true) {

            std::cout
                << ">>> ";

            if (
                !std::getline(
                    std::cin,
                    line
                )
            ) {

                break;
            }

            if (
                line == "exit" ||
                line == "quit"
            ) {

                break;
            }

            try {

                executeLine(
                    line
                );

            } catch (
                const std::exception& e
            ) {

                std::cerr
                    << "Mink error: "
                    << e.what()
                    << std::endl;
            }
        }
    }
};


int main(
    int argc,
    char* argv[]
) {

    MinkRuntime mink;

    if (
        argc >= 2
    ) {

        mink.executeFile(
            argv[1]
        );

        return 0;
    }

    mink.console();

    return 0;
}
