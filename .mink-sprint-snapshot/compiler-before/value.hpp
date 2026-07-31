#pragma once
#include <string>
#include <vector>
#include <unordered_map>

enum class ValueType {
    Null,
    Number,
    String,
    Boolean
};

struct MinkValue {
    ValueType type = ValueType::Null;
    double number = 0;
    std::string string;
    bool boolean = false;

    static MinkValue Number(double v) {
        MinkValue x;
        x.type = ValueType::Number;
        x.number = v;
        return x;
    }

    static MinkValue String(const std::string& v) {
        MinkValue x;
        x.type = ValueType::String;
        x.string = v;
        return x;
    }

    static MinkValue Boolean(bool v) {
        MinkValue x;
        x.type = ValueType::Boolean;
        x.boolean = v;
        return x;
    }

    static MinkValue Null() {
        return MinkValue{};
    }

    std::string toString() const {
        switch (type) {
            case ValueType::Number:
                if (number == (long long)number)
                    return std::to_string((long long)number);
                return std::to_string(number);

            case ValueType::String:
                return string;

            case ValueType::Boolean:
                return boolean ? "true" : "false";

            default:
                return "null";
        }
    }
};
