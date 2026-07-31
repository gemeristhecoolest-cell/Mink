#pragma once
#include "bytecode.hpp"
#include <unordered_map>
#include <vector>
#include <string>

class MinkVM {
    std::vector<MinkValue> stack;
    std::unordered_map<std::string, MinkValue> variables;

    MinkValue pop();
    void push(const MinkValue& value);

public:
    void run(const MinkBytecode& code);
};
