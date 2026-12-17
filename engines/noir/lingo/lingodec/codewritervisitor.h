/*
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at https://mozilla.org/MPL/2.0/.
 */

#ifndef LINGODEC_CODEWRITERVISITOR_H
#define LINGODEC_CODEWRITERVISITOR_H

#include "./ast.h"

namespace NoirLingoDec {

class CodeWriterVisitor: public NoirLingoDec::NodeVisitor {
public:
	CodeWriterVisitor(bool dotSyntax, bool sum, const Common::String &lineEnding = "\n", const Common::String &indentation = "  ")
		: _dot(dotSyntax), _sum(sum), _lineEnding(lineEnding), _indentation(indentation) {}
	virtual ~CodeWriterVisitor() {}
	virtual void visit(const NoirLingoDec::HandlerNode& node) override;
	virtual void visit(const NoirLingoDec::ErrorNode& node) override;
	virtual void visit(const NoirLingoDec::CommentNode& node) override;
	virtual void visit(const NoirLingoDec::NewObjNode& node) override;
	virtual void visit(const NoirLingoDec::LiteralNode& node) override;
	virtual void visit(const NoirLingoDec::IfStmtNode& node) override;
	virtual void visit(const NoirLingoDec::EndCaseNode& node) override;
	virtual void visit(const NoirLingoDec::ObjCallNode& node) override;
	virtual void visit(const NoirLingoDec::PutStmtNode& node) override;
	virtual void visit(const NoirLingoDec::TheExprNode& node) override;
	virtual void visit(const NoirLingoDec::BinaryOpNode& node) override;
	virtual void visit(const NoirLingoDec::CaseStmtNode& node) override;
	virtual void visit(const NoirLingoDec::ExitStmtNode& node) override;
	virtual void visit(const NoirLingoDec::TellStmtNode& node) override;
	virtual void visit(const NoirLingoDec::WhenStmtNode& node) override;
	virtual void visit(const NoirLingoDec::CaseLabelNode& node) override;
	virtual void visit(const NoirLingoDec::ChunkExprNode& node) override;
	virtual void visit(const NoirLingoDec::InverseOpNode& node) override;
	virtual void visit(const NoirLingoDec::ObjCallV4Node& node) override;
	virtual void visit(const NoirLingoDec::OtherwiseNode& node) override;
	virtual void visit(const NoirLingoDec::MemberExprNode& node) override;
	virtual void visit(const NoirLingoDec::ObjPropExprNode& node) override;
	virtual void visit(const NoirLingoDec::PlayCmdStmtNode& node) override;
	virtual void visit(const NoirLingoDec::ThePropExprNode& node) override;
	virtual void visit(const NoirLingoDec::MenuPropExprNode& node) override;
	virtual void visit(const NoirLingoDec::SoundCmdStmtNode& node) override;
	virtual void visit(const NoirLingoDec::SoundPropExprNode& node) override;
	virtual void visit(const NoirLingoDec::AssignmentStmtNode& node) override;
	virtual void visit(const NoirLingoDec::ExitRepeatStmtNode& node) override;
	virtual void visit(const NoirLingoDec::NextRepeatStmtNode& node) override;
	virtual void visit(const NoirLingoDec::ObjBracketExprNode& node) override;
	virtual void visit(const NoirLingoDec::SpritePropExprNode& node) override;
	virtual void visit(const NoirLingoDec::ChunkDeleteStmtNode& node) override;
	virtual void visit(const NoirLingoDec::ChunkHiliteStmtNode& node) override;
	virtual void visit(const NoirLingoDec::RepeatWhileStmtNode& node) override;
	virtual void visit(const NoirLingoDec::MenuItemPropExprNode& node) override;
	virtual void visit(const NoirLingoDec::ObjPropIndexExprNode& node) override;
	virtual void visit(const NoirLingoDec::RepeatWithInStmtNode& node) override;
	virtual void visit(const NoirLingoDec::RepeatWithToStmtNode& node) override;
	virtual void visit(const NoirLingoDec::SpriteWithinExprNode& node) override;
	virtual void visit(const NoirLingoDec::LastStringChunkExprNode& node) override;
	virtual void visit(const NoirLingoDec::SpriteIntersectsExprNode& node) override;
	virtual void visit(const NoirLingoDec::StringChunkCountExprNode& node) override;
	virtual void visit(const NoirLingoDec::VarNode& node) override;
	virtual void visit(const NoirLingoDec::CallNode& node) override;
	virtual void visit(const NoirLingoDec::BlockNode& node) override;
	virtual void visit(const NoirLingoDec::NotOpNode& node) override;

	size_t lineWidth() const { return _lineWidth; }
	void indent();
	void unindent();
	void writeIndentation();
	void write(char c);
	void write(const Common::String& s);
	void writeLine();
	void writeLine(const Common::String& s);
	void write(NoirLingoDec::Datum& datum);

public:
	Common::String _str;

private:
	bool _dot = false;
	bool _sum = false;
	Common::String _lineEnding;
	Common::String _indentation = "  ";
	bool _indentWritten = false;
	int _indent = 0;
	size_t _lineWidth = 0;
};

} // namespace NoirLingoDec

#endif // LINGODEC_CODEWRITERVISITOR_H
