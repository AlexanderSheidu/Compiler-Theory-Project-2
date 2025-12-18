// CMSC 430 Compiler Theory and Design
// Project 4
// UMGC CITE
// Spring 2025
// 2/25/2025
// Alexander Sheidu

// This file contains the bodies of the type checking functions

#include <string>
#include <vector>

using namespace std;

#include "types.h"
#include "listing.h"

void checkAssignment(Types lValue, Types rValue, string message) {
	if (lValue != rValue) {
		appendError(GENERAL_SEMANTIC, "Illegal Narrowing Variable Initialization");
		return;
	}

	if (lValue != MISMATCH && rValue != MISMATCH && lValue != rValue)
		appendError(GENERAL_SEMANTIC, "Type Mismatch on " + message);
}

Types checkWhen(Types true_, Types false_) {
	if (true_ == MISMATCH || false_ == MISMATCH)
		return MISMATCH;
	if (true_ != false_)
		appendError(GENERAL_SEMANTIC, "When Types Mismatch ");
	return true_;
}

Types checkSwitch(Types case_, Types when, Types other) {
	if (case_ != INT_TYPE)
		appendError(GENERAL_SEMANTIC, "Switch Expression Not Integer");
	return checkCases(when, other);
}

Types checkCases(Types left, Types right) {
	if (left == MISMATCH || right == MISMATCH)
		return MISMATCH;
	if (left == NONE || left == right)
		return right;
	appendError(GENERAL_SEMANTIC, "Case Types Mismatch");
	return MISMATCH;
}

Types checkList(Types left) {
	if (left != MISMATCH) 
		return MISMATCH;
	appendError(GENERAL_SEMANTIC, "List Element Types Do Not Match");
	return MISMATCH;
}

Types checkListType(Types left, Types right) {
	if (left != right) { 
		appendError(GENERAL_SEMANTIC, "List Type Does Not Match Element Types");
		return MISMATCH;
	}
	return left;
}

Types checkArithmetic(Types left, Types right) {
	if (left == MISMATCH || right == MISMATCH)
		return MISMATCH;
	if (left == INT_TYPE && right == INT_TYPE)
		return INT_TYPE;
	if (right == CHAR_TYPE) {
		appendError(GENERAL_SEMANTIC, "Arithmetic Operator Requires Numeric Types");
		return MISMATCH;	
	}
	if (left == REAL_TYPE || right == REAL_TYPE)
		return REAL_TYPE;		
	appendError(GENERAL_SEMANTIC, "Integer Type Required");
	return MISMATCH;
}

Types checkSubscript(Types left) {
	if (left != INT_TYPE) {
		appendError(GENERAL_SEMANTIC, "List Subscript Must Be Integer");
		return MISMATCH;
	}

	return left;
}

Types checkRelation(Types left, Types right) {
	if (left != right) {
		appendError(GENERAL_SEMANTIC, "Character Literals Cannot be Compared to Numeric Expressions");
		return MISMATCH;
	}
	return MISMATCH;
}


Types checkRemOp(Types left, Types right) {
	if (left != INT_TYPE || right != INT_TYPE) {
		appendError(GENERAL_SEMANTIC, "Remainder Operator Requires Integer Operands");
		return MISMATCH;	
	}		
	appendError(GENERAL_SEMANTIC, "Integer Type Required");
	return MISMATCH;
}

Types checkElse(Types left) {
	if (left == REAL_TYPE) {
		appendError(GENERAL_SEMANTIC, "If-Elsif-Else Type Mismatch");
		return MISMATCH;
	}

	return MISMATCH;
}

Types checkFold(Types left) {
	if (left != INT_TYPE && left != REAL_TYPE) {
		appendError(GENERAL_SEMANTIC, "Fold Requires A Numeric List");
		return MISMATCH;
	}

	return left;
}
