/*
 * asmcpp - vscode setup for asm and C++
 * This file is part of asmcpp, see https://github.com/metablaster/asmcpp
 * Released under the GPLv2, see https://github.com/metablaster/asmcpp/blob/master/LICENSE.md
 *
 * Copyright (C) 2026 metablaster zebal@protonmail.ch
 */

/**
 * @file exception.hpp
 * @brief Declaration of vkException class
 */

#ifndef EXCEPTION_HPP
#define EXCEPTION_HPP

#include "dynamic.hpp" // ASMCPP_EXPORT

#include <string>      // std::string

namespace asmcpp {
	/**
	 * @class vkException
	 * @brief Custom exception class for VkResult
	 */
	class ASMCPP_EXPORT vkException {
	private:
		std::string _message;

	public:
		/* Destructor */
		~vkException() = default;

		/* Default constructor */
		vkException() = delete;

		/* Construct from VkResult */
		vkException(const std::string& message, const VkResult& result);

		/** Copy constructor */
		vkException(const vkException& other) = default;

		/** Move constructor */
		vkException(vkException&& other) = default;

		/** Copy assignment */
		vkException& operator=(const vkException&) = default;

		/** Move assignment */
		vkException& operator=(vkException&&) = default;

		/* Get the error string */
		const std::string& message() const;
	};
} // namespace asmcpp

#endif
