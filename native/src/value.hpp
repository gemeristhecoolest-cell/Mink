#pragma once

#include <string>
#include <vector>
#include <unordered_map>
#include <variant>
#include <memory>

class MinkValue;

using MinkList = std::vector<MinkValue>;
using MinkDict = std::unordered_map<std::string, MinkValue>;

class MinkValue {

public:

    enum class Type {
        NONE,
        BOOLEAN,
        INTEGER,
        FLOAT,
        STRING,
        LIST,
        DICT
    };

private:

    Type type;

    std::variant<
        std::monostate,
        bool,
        long long,
        double,
        std::string,
        std::shared_ptr<MinkList>,
        std::shared_ptr<MinkDict>
    > data;

public:

    MinkValue();

    MinkValue(bool value);

    MinkValue(long long value);

    MinkValue(int value);

    MinkValue(double value);

    MinkValue(
        const std::string& value
    );

    MinkValue(
        const char* value
    );

    Type getType() const;

    bool isNone() const;

    bool isNumber() const;

    long long asInteger() const;

    double asFloat() const;

    bool asBoolean() const;

    std::string asString() const;

    std::string toString() const;

    std::shared_ptr<MinkList> asList();

    std::shared_ptr<MinkDict> asDict();
};
