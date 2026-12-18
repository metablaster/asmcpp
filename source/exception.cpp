/*
 * asmcpp - vscode setup for asm and C++
 * This file is part of asmcpp, see https://github.com/metablaster/asmcpp
 * Released under the GPLv2, see https://github.com/metablaster/asmcpp/blob/master/LICENSE.md
 *
 * Copyright (C) 2026 metablaster zebal@protonmail.ch
 */

/**
 * @file exception.hpp
 * @brief Definition of vkException class
 */

#include "pch.hpp" // Precompiled header

#include "exception.hpp" // Main header

namespace asmcpp {
	vkException::vkException(const std::string& message, const VkResult& result) {
		_message = std::string(message) + " " + string_VkResult(result);
	}

	const std::string& vkException::message() const {
		return _message;
	}
} // namespace asmcpp
