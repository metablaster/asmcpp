
//
// Includes test
//

// SortIncludes
#include <functional>
#include <iostream>
#include <iterator>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <vector>

//
// Global scope
//

// BreakBeforeBraces
// AfterExternBlock
extern "C"
{
	// UseTab
	// TabWidth
	int extern_foo();
}

// IndentExternBlock
extern "C"
{
	void foo();
}

void callFunction(int, int, int, int, int, int);

bool foo2()
{
	// BUG: break after std::endl but no option to control it
	// https://stackoverflow.com/questions/67809683/start-each-from-a-new-line-in-c-with-clang-format
	std::cout << "A" << "B" << "C" << "D";

	std::cout << "A" << "B" << std::endl
			  << "C" << "D";

	return true;
}

//
// General test
//

// Standard
std::vector<std::set<int>> x;

//
// Preprocessor test
//

// PPIndentWidth
#ifdef __linux__
	#define FOO
#else
	#define BAR
#endif

//
// Using directives test
//

// SortUsingDeclarations
using std::function;
using std::iterator;
using std::set;
using std::shared_ptr;

//
// Indentation test
//

// IndentWidth
class SomeClass
{
public:
	SomeClass(const char*, const char*, const char*);

	// ConstructorInitializerIndentWidth
	SomeClass() :
		foo("test"),
		bar("test2"),
		baz("test3")
	{
	}

	std::string foo;
	std::string bar;
	std::string baz;
};

struct SomeStruct
{
	std::string foo;
	std::string bar;
	std::string baz;
};

// BracedInitializerIndentWidth
class SomeClass c
{
	"foo", "bar", "baz",
};

auto s = SomeStruct{
	.foo = "foo",
	.bar = "bar",
	.baz = "baz",
};

// ContinuationIndentWidth
int longFunction(int);

int i =           // VeryVeryVeryVeryVeryLongComment
	longFunction( // Again a long comment
		3333);

// IndentPPDirectives
#if FOO2
	#if BAR
		#include <vector>
	#endif
#endif

// NamespaceIndentation
namespace out
{
	int i;

	namespace in
	{
		int i;
	}
} // namespace out

// IndentAccessModifiers
class C
{
	class D
	{
	public:
		void bar45() {};

	protected:
		D();
	};
};

// IndentGotoLabels
int fg()
{
	if (foo2())
	{
label1:
		bar2();
	}
label2:
	return 1;
}

// IndentRequiresClause
template<typename It>
requires std::is_pointer<It>::value
void sort(It begin, It end)
{
	//....
}

// RequiresExpressionIndentation
template<typename T>
concept C = requires(T t) {
	std::is_abstract<T>::value;
};

// IndentWrappedFunctionNames
using VerySuperDuperJumboAsHellLongReturnTypeWhichExceedsSomeLengthLimit = void;

VerySuperDuperJumboAsHellLongReturnTypeWhichExceedsSomeLengthLimit
LoooooooooooooooooooooooooooooooongFunctionDeclaration();

void test_indentation()
{
	// IndentCaseBlocks
	switch (4)
	{
		// IndentCaseLabels
		case 1:
		{
			bar2();
			break;
		}
		default:
		{
			bar2();
		}
	}

	// LambdaBodyIndentation
	using SomeReallyLongLambdaSignatureArgument = int;
	int someMethod(std::function<int(int)>);

	someMethod(
		[](SomeReallyLongLambdaSignatureArgument foo)
	{
		return foo;
	});
}

//
// Breaking test
//

// CompactNamespaces
namespace Foo
{
	namespace Bar
	{
	}
} // namespace Foo

// BreakAfterReturnType
// NOTE: Version 19
bool bar2() {};

int f()
{
	return 1;
}

using ExtremelyLongTypeNameExtremelyLongTypeName = int;

ExtremelyLongTypeNameExtremelyLongTypeName
AnotherLongName();

// BreakFunctionDefinitionParameters
// NOTE: Version 19
void functionDefinition(int AAA, int BBB)
{
}

// AllowBreakBeforeNoexceptSpecifier
void foobar(int arg1, double arg2) noexcept(
	noexcept(callFunction(1, 2, 3, 4, 5, 6)) &&
	noexcept(callFunction(1, 2, 3, 4, 5, 6)));

// BreakInheritanceList
class Base1
{
};

class Base2
{
};

class Foo :
	Base1,
	Base2
{
};

// BreakConstructorInitializers
struct SSS
{
	// ConstructorInitializerIndentWidth
	// PackConstructorInitializers
	SSS::SSS() :
		x(initializer1()),
		y(initializer2())
	{
	}

	int x, y;

	int initializer1() {};
	int initializer2() {};
};

// BreakAdjacentStringLiterals
auto f3()
{
	return "Code"
		   "\0\52\26\55\55\0"
		   "x013"
		   "\02\xBA";
}

// BreakTemplateDeclarations
// NOTE : Version 19
template<typename T>
T foo_template()
{
}

template<typename T>
T foo_template(int aaaaaaaaaaaaaaaaaaaaa, int bbbbbbbbbbbbbbbbbbbbb)
{
}

// BreakBeforeConceptDeclarations
template<typename T>
concept C = std::is_abstract<T>::value;

// RequiresClausePosition
template<typename It>
requires std::is_pointer<It>::value
void sort2(It begin, It end)
{
	//....
}

// Declaration for test_breaking()
int someVerySuperDuperJumboAsHellLongFunction()
{
	return 0;
}

void test_breaking()
{
	// BreakAfterAttributes
	[[maybe_unused]] int i = 44;
	[[gnu::const]] [[maybe_unused]] int j;

	[[nodiscard]] inline int attribute_function();
	[[gnu::const]] [[nodiscard]] int g();

	[[likely]] if (true)
		f();
	else
		g();

	switch (i)
	{
		[[unlikely]] case 1:
			++i;
			break;
		[[likely]] default:
			return;
	}

	// BreakBeforeBinaryOperators
	int aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa = 0;
	int aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa = 0;
	int aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa = 0;
	int ccccccccccccccccccccccccccccccccccccccccc = 0;
	using VerySuperDuperJumboAsHellLongReturnType = int;

	VerySuperDuperJumboAsHellLongReturnType VerySuperDuperJumboAsHellVariable =
		someVerySuperDuperJumboAsHellLongFunction();

	bool value = aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa +
						 aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa ==
					 aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa &&
				 aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa >
					 ccccccccccccccccccccccccccccccccccccccccc;

	// BreakBeforeTernaryOperators
	bool veryVeryVeryVeryVeryVeryVeryVeryVeryVeryVeryLongDescription = false;
	veryVeryVeryVeryVeryVeryVeryVeryVeryVeryVeryLongDescription ?
		"firstValue" :
		"SecondValueVeryVeryVeryVeryLong";

	// BreakBeforeInlineASMColon
	asm("cmoveq %1, %2, %[result]"
		: [result] "=r"("s")
		: "r"(3), "r"(new int), "[result]"(2));

	// BreakStringLiterals
	const char* x =
		"veryVeryVeryVeryVeryVe"
		"ryVeryVeryVeryVeryVery"
		"VeryLongString";

	// AlwaysBreakBeforeMultilineStrings
	auto aaaa =
		"bbbb"
		"bbbb"
		"cccc";
}

//
// Wrapping test
//

// BinPackArguments
int aaaaaaaaaaaaaaaaaaaa;
int aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa;

void f(int, int, int)
{
	f(aaaaaaaaaaaaaaaaaaaa,
		aaaaaaaaaaaaaaaaaaaa,
		aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa);
}

// BinPackParameters
void f(int aaaaaaaaaaaaaaaaaaaa,
	int aaaaaaaaaaaaaaaaaaaaa,
	int aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa)
{
}

struct PackCtor
{
	// PackConstructorInitializers
	PackCtor::PackCtor() :
		x(1),
		y(2)
	{
	}

	int x, y;
};

void test_wrapping()
{
	// AllowAllArgumentsOnNextLine
	callFunction(
		1'111'111'111,
		22'222'222'222,
		33'333'333'333,
		44'444'444'444'444,
		5'555'555'555'555'555,
		666'666'666'666'666);

	// AllowAllParametersOfDeclarationOnNextLine
	void myFunction(
		int aaaaaaaaaa, int bbbbbbbbbbbb, int cccccccccc, int dddddddddddddd, int eeeeeeeeeeeeeeee);
}

//
// Brace Wrapping test
//

void test_brace_wrapping()
{
	// BraceWrappingAfterControlStatementStyle
	if (bar2())
	{
	}
	else
	{
	}

	for (int i = 0; i < 10; ++i)
	{
	}

	// BeforeLambdaBody
	void connect(std::function<int()>);

	connect(
		[]()
	{
		return foo2();
	});

	// BeforeWhile
	do
	{
		foo2();
	} while (1);

	// AfterCaseLabel
	switch (foo2())
	{
		{
			case 1:
			{
				bar2();
				break;
			}
			default:
			{
				bar2();
			}
		}
	}

	// BeforeElse
	if (false)
	{
	}
	else
	{
	}

	// BeforeCatch
	try
	{
		foo2();
	}
	catch (...)
	{
	}
}

// AfterNamespace
namespace AfterNamespace
{
	int foo2();
	int bar2();
} // namespace AfterNamespace

// AfterClass
class foobarclass
{
};

// AfterStruct
struct foobar_struct
{
};

// AfterUnion
union foo_union
{
	int x;
};

// AfterEnum
enum
{
	elem1
};

// AfterFunction
void foo3()
{
	bar2();
	bar2();
}

// SplitEmptyNamespace
namespace SplitEmptyNamespace
{
}

// SplitEmptyRecord
class SplitEmptyRecord
{
};

// SplitEmptyFunction
int f2()
{
}

//
// Alignment test
//

// AccessModifierOffset
struct test
{
public:
	int a;
	int b;
	std::string s;

private:
};

// AlignAfterOpenBracket
void someLongFunction(int argument1, int argument2, int argument3, int argument4, int argument5);

// AlignArrayOfStructures: None
struct test demo[] = { { 56, 23, "hello" }, { -1, 93463, "world" }, { 7, 5, "!!" } };

// AlignEscapedNewlines
#define A     \
    int aaaa; \
    int b;    \
    int dddddddddd;

// AlignConsecutiveBitFields
class bit_fields
{
	int aaaa : 1;
	int b    : 12;
	/* A comment. */
	int n : 8;
};

std::string test_alignment()
{
	// AlignOperands:
	int aaa = 11'111'111'111'111'111'111'111'111'111 + 2'222'222'222'222'222'222'222'222'222'222 +
			  33'333'333'333'333'333'333'333 + 44'444'444'444'444'444'444'444'444;

	// PointerAlignment
	int* a = new int;

	// ReferenceAlignment
	int& ref = *a;

	// AlignTrailingComments
	int a;      // all these
	int ab;     // comments are

	int abcdef; // aligned

	// AlignConsecutiveAssignments
	// AcrossEmptyLines
	int a = 1;

	int somelongname = 2;
	double c = 3;

	int d = 3;

	// AcrossComments
	int d = 3;
	/* A comment. */
	double e = 4;

	// AlignCompound
	*a &= 2;
	int bbb = 2;

	// AlignFunctionPointers
	unsigned i;
	int& r = bbb;
	int* p;
	int (*f)();

	// PadOperators
	*a >>= 2;
	bbb = 2;

	*a = 2;
	bbb >>= 2;

	// AlignConsecutiveDeclarations
	int aaaa = 12;
	float b = 23;

	std::string ccc;

	// AlignConsecutiveShortCaseStatements
	enum log
	{
		info,
		warning
	};

	log level;

	switch (level)
	{
		case log::info:
			return "info:";
		case log::warning:
			return "warning:";
		default:
			return "";
	};

// AlignConsecutiveMacros:
#define SHORT_NAME       42
#define LONGER_NAME      0x007f
#define EVEN_LONGER_NAME (2)
#define foo(x)           (x * x)
#define bar(y, z)        (y + z)
}

//
// Short statements test
//

// ShortNamespaceLines
namespace a
{
	int foo;
}

// AllowShortFunctionsOnASingleLine
void short_f(int arg1, double arg2);

class Foo
{
	void f()
	{
		short_f(1, 2.f);
	}
};

void f77()
{
}

// AllowShortCompoundRequirementOnASingleLine
template<typename T>
concept c = requires(T x) {
	{ x + 1 } -> std::same_as<int>;
};

std::string test_short_statements()
{
	// AllowShortLambdasOnASingleLine
	auto lambda = [](int a) {};
	auto lambda2 = [](int a)
	{
		return a;
	};

	// AllowShortBlocksOnASingleLine:
	while (true)
	{
	}

	while (true)
	{
		continue;
	}

	// AllowShortLoopsOnASingleLine
	while (true)
		continue;

	// AllowShortIfStatementsOnASingleLine
	if (1) return;

	if (2) return;
	else return;

	if (3) return;
	else
	{
		return;
	}

	// AllowShortEnumsOnASingleLine
	enum
	{
		en1,
		en2
	} myEnum;

	// AllowShortCaseExpressionOnASingleLine
	// NOTE: Version 19
	switch (myEnum)
	{
		case en1:
			1;
		default:
			0;
	};

	// AllowShortCaseLabelsOnASingleLine
	int x = 1;
	switch (x)
	{
		{
			case 1:
				x = 1;
				break;
			case 2:
				return;
		}
	}
}

//
//  Spacing test
//

// SpaceBeforeParensOptions
// AfterFunctionDeclarationName
void f33();

// AfterFunctionDefinitionName
void f22()
{
}

// AfterRequiresInClause
template<typename T>
requires(std::is_pointer<T>::value)
void fff()
{
}

// AfterRequiresInExpression
template<typename T>
concept C = requires(T t) {
	std::is_abstract<T>::value;
};

// BeforeNonEmptyParentheses
void file_function(int a);

// SpacesInParensOptions
// InEmptyParentheses
void f444()
{
	int x[] = { foo2(), bar2() };
	if (true)
	{
		f();
	}
}

// SpacesInSquareBrackets
std::unique_ptr<int[]> foo22()
{
	// Won't be affected
}

// SpaceAfterTemplateKeyword
template<int>
void foo_template();

void test_spacing()
{
	// SpaceBeforeParensOptions
	// AfterControlStatements
	if (false)
	{
	}

	class overload
	{
		// AfterOverloadedOperator
		void operator++(int a);
	};

	// AfterPlacementOperator
	int* buff = 0;
	new (buff) int;

	// TODO: No test case
	// AfterIfMacros

	// TODO: No test case
	// AfterForeachMacros

	// SpacesInParensOptions
	// InConditionalStatements
	if (false)
	{
		///...
	}

	while (i < 5)
	{
		///...
	}

	// InCStyleCasts
	double y = 0.0;
	auto x = (int) y;

	// SpaceInEmptyBlock
	while (true)
	{
	}

	// SpacesInAngles
	static_cast<int>(44.99);

	// SpacesInSquareBrackets
	int a[5];

	// SpaceBeforeSquareBrackets
	int a[5][5];

	// SpaceBeforeAssignmentOperators
	int x = 5;
	x += 42;

	// SpaceAfterLogicalNot
	!foo2();

	// SpaceAroundPointerQualifiers
	void* const* x = NULL;

	// SpaceBeforeCpp11BracedList
	struct Bar
	{
		int x;
	};

	Bar foo{ 3 };
	std::vector<int> values{ 1, 2, 3 };

	// SpaceBeforeCaseColon
	switch (1)
	{
		case 1:
			break;
		default:
			return;
	}

	// SpaceAfterCStyleCast
	(int) i;

	// BitFieldColonSpacing
	struct test
	{
		unsigned bf : 2;
	};

	// SpaceBeforeRangeBasedForLoopColon
	for (auto v : values)
	{
	}

	// SpaceBeforeInheritanceColon
	class Base
	{
	};

	class Foo : Base
	{
	public:
		// SpaceBeforeCtorInitializerColon
		Foo(int y) :
			x(y)
		{
		}

		int x;
	};

	// SpacesInLineCommentPrefix (add some spaces to test)
	int test_comment = 0;

	// SpacesBeforeTrailingComments
	if (true)
	{        // foo1
		f(); // bar
	} // foo
}

//
// Empty lines test
//

// MaxEmptyLinesToKeep
int f5()
{
	int i = 1;
	i = foo2();

	return i;
}

// EmptyLineBeforeAccessModifier
struct foo33
{
private:
	int i;

protected:
	int j;
	/* comment */

public:
	void foo44()
	{
	}

private:

protected:
};

// EmptyLineAfterAccessModifier
struct foo
{
	// IndentAccessModifiers

private:
	int i;

protected:
	int j;
	/* comment */

public:
	void foo2()
	{
	}

private:

protected:
};

// SeparateDefinitionBlocks
struct Foo
{
	int a, b, c;
};

namespace Ns
{
	class Bar
	{
	public:
		struct Foobar
		{
			int a;
			int b;
		};

	private:
		int t;

		int method1()
		{
			// ...
		}

		enum List
		{
			ITEM1,
			ITEM2
		};

		template<typename T>
		int method2(T x)
		{
			// ...
		}

		int i, j, k;

		int method3(int par)
		{
			// ...
		}
	};

	class C
	{
	};
} // namespace Ns

void test_empty_lines()
{
	// KeepEmptyLinesAtTheStartOfBlocks
	if (false)
	{
		{
			bar2();
		}
	}
}

//
// Comments test
//

// FixNamespaceComments
namespace longNamespace
{
	void foo44();
	void bar45();
} // namespace longNamespace

// ReflowComments
// veryVeryVeryVeryVeryVeryVeryVeryVeryVeryVeryLongComment with plenty of information
/* second veryVeryVeryVeryVeryVeryVeryVeryVeryVeryVeryLongComment with plenty of information */

//
// Macros test
//

//
// Trimming test
//

//
// Unsorted options
//

void test_unsorted_options()
{
	// IntegerLiteralSeparator
	auto b1 = 0b10'1101;
	auto b2 = 0b110'1101;

	auto d1 = 2023;
	auto d2 = 10000;

	auto h1 = 0xA'BC'DE;
	auto h2 = 0xAB'CD'EF;

	// Cpp11BracedListStyle
	std::vector<int> x{ 1, 2, 3, 4 };
	new int[3]{ 1, 2, 3 };
}

// KeepEmptyLinesAtEOF
// InsertNewlineAtEOF
