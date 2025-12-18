// CMSC 430 Compiler Theory and Design
// Project 4
// UMGC CITE
// Spring 2025
// 2/25/2025
// Alexander Sheidu

// This file contains type definitions and the function
// prototypes for the type checking functions

typedef char* CharPtr;

enum Types {MISMATCH, INT_TYPE, CHAR_TYPE, REAL_TYPE, NONE};

void checkAssignment(Types lValue, Types rValue, string message);
Types checkWhen(Types true_, Types false_);
Types checkSwitch(Types case_, Types when, Types other);
Types checkCases(Types left, Types right);
Types checkArithmetic(Types left, Types right);
Types checkList(Types left);
Types checkListType(Types left, Types right);
Types checkSubscript(Types left);
Types checkRelation(Types left, Types right);
Types checkRemOp(Types left, Types right);
Types checkElse(Types left);
Types checkFold(Types left);
