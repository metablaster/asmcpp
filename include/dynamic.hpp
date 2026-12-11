/*
 * asmcpp - vscode setup for asm and C++
 * This file is part of asmcpp, see https://github.com/metablaster/asmcpp
 * Released under the GPLv2, see https://github.com/metablaster/asmcpp/blob/master/LICENSE.md
 *
 * Copyright (C) 2026 metablaster zebal@protonmail.ch
 */

/**
 * @file dynamic.hpp
 * @brief Shared library export macros
 */

#ifndef DYNAMIC_HPP
#define DYNAMIC_HPP

#ifdef __linux__

	#ifdef COMPILE_ASMCPP_SHARED
		#define ASMCPP_EXPORT __attribute__((visibility("default")))
		#define ASMCPP_LOCAL __attribute__((visibility("hidden")))
	#else
		#define ASMCPP_EXPORT
		#define ASMCPP_LOCAL
	#endif // COMPILE_ASMCPP_SHARED

#elif defined _WIN32

	#ifdef COMPILE_ASMCPP_SHARED
		#define ASMCPP_EXPORT __declspec(dllexport)
	#elif defined(LINK_ASMCPP)
		#define ASMCPP_EXPORT __declspec(dllimport)
	#else  // Not dealing with dynamic library
		#define ASMCPP_EXPORT
	#endif // COMPILE_ASMCPP_SHARED

	#define ASMCPP_LOCAL

#endif

#endif // DYNAMIC_HPP
