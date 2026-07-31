# Mink Bytecode

Mink programs compile into Mink Bytecode.

The bytecode instruction set begins with:

PUSH
LOAD
STORE

ADD
SUBTRACT
MULTIPLY
DIVIDE

EQUAL
NOT_EQUAL
GREATER
LESS
GREATER_EQUAL
LESS_EQUAL

JUMP
JUMP_IF_FALSE

CALL
RETURN

PRINT

HALT

Example Mink:

Set score to 10

Add 5 to score

Say score

Compiles conceptually to:

PUSH 10
STORE score

LOAD score
PUSH 5
ADD
STORE score

LOAD score
PRINT

HALT
