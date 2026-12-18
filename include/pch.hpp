/*
 * asmcpp - vscode setup for asm and C++
 * This file is part of asmcpp, see https://github.com/metablaster/asmcpp
 * Released under the GPLv2, see https://github.com/metablaster/asmcpp/blob/master/LICENSE.md
 *
 * Copyright (C) 2026 metablaster zebal@protonmail.ch
 */

/**
 * @file pch.hpp
 * @brief This is a precompiled header file
 * Files listed below are compiled only once, improving build performance for future builds
 * This also affects intelliSense performance, including code completion and code browsing features
 * However, files listed here are ALL re-compiled if any one of them is updated between builds
 * Do not add files here that you will be updating frequently as this negates the performance advantage
 */

#ifndef PCH_HPP
#define PCH_HPP

#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-parameter"

#define GLFW_INCLUDE_VULKAN
#include <GLFW/glfw3.h>                       // window.hpp
#include <imgui/backends/imgui_impl_glfw.h>   // window.cpp
#include <imgui/backends/imgui_impl_vulkan.h> // window.cpp
#include <imgui/imgui.h>                      // window.cpp
#include <pwd.h>                              // log.cpp
#include <unistd.h>                           // log.cpp (getpwuid), software.cpp (access)
#include <vulkan/vk_enum_string_helper.h>     // exception.cpp

#include <algorithm>                          // window.cpp (std::clamp)
#include <cassert>                            // window.cpp (assert)
#include <chrono>                             // log.cpp
#include <cstdint>                            // window.cpp (UINT32_MAX)
#include <cstdlib>                            // log.cpp
#include <ctime>                              // log.cpp
#include <filesystem>                         // log.cpp
#include <fstream>                            // log.cpp
#include <iomanip>                            // log.cpp
#include <iostream>                           // log.cpp
#include <source_location>                    // log.cpp
#include <sstream>                            // log.cpp
#include <string>                             // log.cpp

#pragma GCC diagnostic pop

#endif // PCH_HPP
