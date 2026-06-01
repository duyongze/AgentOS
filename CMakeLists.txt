cmake_minimum_required(VERSION 3.16)

project(AgentOS)

include(cmake/find_lua.cmake)

add_subdirectory(aos)
add_subdirectory(ashell)