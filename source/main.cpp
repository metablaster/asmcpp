/*
 * asmcpp - vscode setup for asm and C++
 * This file is part of asmcpp, see https://github.com/metablaster/asmcpp
 * Released under the GPLv2, see https://github.com/metablaster/asmcpp/blob/master/LICENSE.md
 *
 * Copyright (C) 2026 metablaster zebal@protonmail.ch
 */

/**
 * @file main.cpp
 * @brief program entry point
 */

#include "pch.hpp"       // Precompiled header

#include "exception.hpp" // vkException
#include "log.hpp"       // log_warning
#include "window.hpp"    // Window
using namespace asmcpp;

int main(/* int argc, char* argv[] */) {
	Window* window = nullptr;

	try {
		if (glfwInit() != GLFW_TRUE) {
			const char* description;
			static_cast<void>(glfwGetError(&description));

			if (description) {
				throw std::runtime_error(std::string("Failed to init GLFW ") + description);
			}

			throw std::runtime_error("Failed to init GLFW");
		}

		window = new Window(300, 200, "Vulkan");
		window->Run();
	} catch (const std::runtime_error& re) {
		std::cerr << re.what() << std::endl;
	} catch (const vkException& ex) {
		std::cerr << ex.message() << std::endl;
	}

	delete window;
	glfwTerminate();
	return 0;
}
