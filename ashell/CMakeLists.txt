cmake_minimum_required(VERSION 3.16)

project(AShell)

add_compile_options("$<$<CXX_COMPILER_ID:MSVC>:/source-charset:utf-8>")

set(CMAKE_C_STANDARD 99)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

set(CMAKE_WINDOWS_EXPORT_ALL_SYMBOLS ON)

set_property(GLOBAL PROPERTY USE_FOLDERS ON) 

set(ENV{HomeDir}  ${CMAKE_CURRENT_LIST_DIR}/out/${CMAKE_SYSTEM_NAME})

set (ASHELL_BIN_DIR  ${CMAKE_CURRENT_BINARY_DIR})
set (ASHELL_TOP_DIR  ${CMAKE_CURRENT_SOURCE_DIR})  #  CMAKE_SOURCE_DIR
set (ASHELL_SRC_DIR  ${CMAKE_CURRENT_SOURCE_DIR}/src)

set (ASHELL_INC_DIRS ${ASHELL_TOP_DIR}/     ${ASHELL_SRC_DIR}/       )

#  Set Target Info
set(CMAKE_INSTALL_PREFIX           ${CMAKE_BINARY_DIR}/install CACHE PATH "Where to install output files")
set(CMAKE_DEBUG_POSTFIX            d                      )
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/)

if(CMAKE_SIZEOF_VOID_P EQUAL 8)
    message(STATUS "64-bit _O_SRCS: ${_O_SRCS}")
elseif(CMAKE_SIZEOF_VOID_P EQUAL 4)
    message(STATUS "32-bit _O_SRCS: ${_O_SRCS}")
else()
    message(STATUS "Unknown architecture")
endif()

configure_file     (${ASHELL_SRC_DIR}/ashell_config.h.in             ${ASHELL_SRC_DIR}/ashell_config.h)

file(GLOB         ASHELL_SRCS_LIST    RELATIVE ${ASHELL_TOP_DIR} "${ASHELL_SRC_DIR}/*.c*" "${ASHELL_SRC_DIR}/*.h*")
file(GLOB         ASHELL_APP_LIST     RELATIVE ${ASHELL_TOP_DIR} "${ASHELL_SRC_DIR}/*main.c*"  )
file(GLOB         ASHELL_SRCS_FILTER  RELATIVE ${ASHELL_TOP_DIR} "${ASHELL_SRC_DIR}/Log.c*"  )

file(GLOB         ASHELL_HDRS_LIST    RELATIVE ${ASHELL_TOP_DIR} ${ASHELL_SRC_DIR}/*.h)

source_group(TREE ${ASHELL_TOP_DIR}    FILES ${ASHELL_SRCS_LIST} )

list(REMOVE_ITEM  ASHELL_SRCS_LIST ${ASHELL_APP_LIST} ${ASHELL_SRCS_FILTER})

message("[INFO] ASHELL_SRCS_LIST:${ASHELL_SRCS_LIST}")

# include(cmake/find_lua.cmake)

if(CMAKE_HOST_SYSTEM_NAME MATCHES "Windows")
    set (sys_dep_libs            setupapi winmm imm32 version                                )
endif()

set (ASHELL_DEP_LIBS   ${LIBHIDAPI_LIBRARIES}      )

#set (ASHELL_DEP_DEFS    )

set                       (  ASHELL_STATIC               open_ashell_static)
add_library               (${ASHELL_STATIC}   STATIC     ${ASHELL_SRCS_LIST})
target_compile_definitions(${ASHELL_STATIC}   PRIVATE    ${ASHELL_DEP_DEFS}      ASHELL_LIB_STATIC)
target_include_directories(${ASHELL_STATIC}   PUBLIC     ${ASHELL_INC_DIRS} )
target_link_directories   (${ASHELL_STATIC}   PUBLIC     ${ASHELL_LIB_DIRS} )
target_link_libraries     (${ASHELL_STATIC}   PUBLIC     ${ASHELL_DEP_LIBS}    ${sys_dep_libs}             )
if(MSVC)
    target_compile_options    (${ASHELL_STATIC}   PRIVATE     /Z7     /W4          )
endif()
set_target_properties     (${ASHELL_STATIC}   PROPERTIES CLEAN_DIRECT_OUTPUT 1     OUTPUT_NAME "open_ashell"   )

set                       (  ASHELL_SHARED               open_ashell_shared)
add_library               (${ASHELL_SHARED}   SHARED     ${ASHELL_SRCS_LIST})
target_compile_definitions(${ASHELL_SHARED}   PRIVATE    ${ASHELL_DEP_DEFS}     ASHELL_LIB_EXPORTS)
target_include_directories(${ASHELL_SHARED}   PUBLIC     ${ASHELL_INC_DIRS} )
target_link_directories   (${ASHELL_SHARED}   PUBLIC     ${ASHELL_LIB_DIRS} )
target_link_libraries     (${ASHELL_SHARED}   PUBLIC     ${ASHELL_DEP_LIBS}    ${sys_dep_libs}             ) #  ${sys_dep_libs}
if(MSVC)
    target_compile_options    (${ASHELL_SHARED}   PRIVATE     /Z7     /W4          )
endif()
set_target_properties     (${ASHELL_SHARED}   PROPERTIES CLEAN_DIRECT_OUTPUT 1     OUTPUT_NAME "open_ashell"   )
set_target_properties     (${ASHELL_SHARED}   PROPERTIES PUBLIC_HEADER             "${ASHELL_HDRS_LIST}")

set                       (  ASHELL_APP                open_ashell_app)
add_executable            (${ASHELL_APP}               ${ASHELL_APP_LIST} )
target_compile_definitions(${ASHELL_APP}   PRIVATE     ${ASHELL_DEP_DEFS} )
target_include_directories(${ASHELL_APP}   PUBLIC      ${ASHELL_INC_DIRS} )
target_link_directories   (${ASHELL_APP}   PUBLIC      ${ASHELL_LIB_DIRS} )
#target_link_libraries     (${ASHELL_APP}               ${ASHELL_STATIC}   )  # 
target_link_libraries     (${ASHELL_APP}               ${ASHELL_SHARED}   )  # must be REALSE

if(MSVC)
	set_target_properties     (${ASHELL_APP}   PROPERTIES		VS_DEBUGGER_ENVIRONMENT "PATH=%PATH%;${ASHELL_LIB_DIRS}"	)
endif()

SET(install_targets ${ASHELL_STATIC}    ${ASHELL_SHARED}    ${ASHELL_APP})
SET(install_hdr_dir include)

INSTALL(TARGETS ${install_targets}
        RUNTIME DESTINATION bin
        LIBRARY DESTINATION lib
        ARCHIVE DESTINATION lib
        PUBLIC_HEADER DESTINATION ${install_hdr_dir}
       )

install(FILES      ${ASHELL_HDRS_LIST} DESTINATION ${install_hdr_dir})
install(DIRECTORY  "inc_sub_dir"             DESTINATION ${install_hdr_dir} FILES_MATCHING PATTERN "*.h")