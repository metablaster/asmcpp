
// https://en.cppreference.com/cpp/language/modules

export module testmodule; // declares the primary module interface unit for named module 'testmodule'

// foo() will be visible by translations units importing 'testmodule'
export char const* foo() { return "hello"; }

// bar() will NOT be visible
char const* bar() { return "world"; }

// Both one() and zero() will be visible
export
{
    int one()  { return 1; }
    int zero() { return 0; }
}

// Exporting namespaces also works: hi::english() and hi::french() will be visible.
export namespace hi
{
    char const* english() { return "Hi!"; }
    char const* french()  { return "Salut!"; }
}
