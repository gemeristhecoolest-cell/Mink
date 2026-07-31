#include "value.hpp"

#include <sstream>
#include <stdexcept>

MinkValue::MinkValue()
    : type(Type::NONE),
      data(std::monostate{}) {}

MinkValue::MinkValue(bool value)
    : type(Type::BOOLEAN),
      data(value) {}

MinkValue::MinkValue(long long value)
    : type(Type::INTEGER),
      data(value) {}

MinkValue::MinkValue(int value)
    : type(Type::INTEGER),
      data((long long)value) {}

MinkValue::MinkValue(double value)
    : type(Type::FLOAT),
      data(value) {}

MinkValue::MinkValue(
    const std::string& value
)
    : type(Type::STRING),
      data(value) {}

MinkValue::MinkValue(
    const char* value
)
    : type(Type::STRING),
      data(std::string(value)) {}

MinkValue::Type
MinkValue::getType() const {

    return type;
}

bool
MinkValue::isNone() const {

    return type == Type::NONE;
}

bool
MinkValue::isNumber() const {

    return (
        type == Type::INTEGER ||
        type == Type::FLOAT
    );
}

long long
MinkValue::asInteger() const {

    if (
        type == Type::INTEGER
    ) {

        return std::get<long long>(
            data
        );
    }

    if (
        type == Type::FLOAT
    ) {

        return (long long)
            std::get<double>(
                data
            );
    }

    throw std::runtime_error(
        "Mink value is not a number"
    );
}

double
MinkValue::asFloat() const {

    if (
        type == Type::FLOAT
    ) {

        return std::get<double>(
            data
        );
    }

    if (
        type == Type::INTEGER
    ) {

        return (double)
            std::get<long long>(
                data
            );
    }

    throw std::runtime_error(
        "Mink value is not a number"
    );
}

bool
MinkValue::asBoolean() const {

    if (
        type == Type::BOOLEAN
    ) {

        return std::get<bool>(
            data
        );
    }

    if (
        type == Type::NONE
    ) {

        return false;
    }

    if (
        isNumber()
    ) {

        return asFloat() != 0;
    }

    if (
        type == Type::STRING
    ) {

        return !std::get<std::string>(
            data
        ).empty();
    }

    return true;
}

std::string
MinkValue::asString() const {

    if (
        type == Type::STRING
    ) {

        return std::get<std::string>(
            data
        );
    }

    return toString();
}

std::string
MinkValue::toString() const {

    switch (type) {

        case Type::NONE:

            return "none";

        case Type::BOOLEAN:

            return std::get<bool>(
                data
            )
                ? "true"
                : "false";

        case Type::INTEGER:

            return std::to_string(
                std::get<long long>(
                    data
                )
            );

        case Type::FLOAT: {

            std::ostringstream out;

            out << std::get<double>(
                data
            );

            return out.str();
        }

        case Type::STRING:

            return std::get<std::string>(
                data
            );

        case Type::LIST: {

            std::string result = "[";

            auto list =
                std::get<std::shared_ptr<MinkList>>(
                    data
                );

            for (
                size_t i = 0;
                i < list->size();
                i++
            ) {

                if (i > 0)
                    result += ", ";

                result +=
                    (*list)[i].toString();
            }

            result += "]";

            return result;
        }

        case Type::DICT:

            return "{dict}";
    }

    return "none";
}

std::shared_ptr<MinkList>
MinkValue::asList() {

    if (
        type != Type::LIST
    ) {

        throw std::runtime_error(
            "Mink value is not a list"
        );
    }

    return std::get<
        std::shared_ptr<MinkList>
    >(data);
}

std::shared_ptr<MinkDict>
MinkValue::asDict() {

    if (
        type != Type::DICT
    ) {

        throw std::runtime_error(
            "Mink value is not a dictionary"
        );
    }

    return std::get<
        std::shared_ptr<MinkDict>
    >(data);
}
