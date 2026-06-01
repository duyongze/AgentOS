cmake_minimum_required(VERSION 3.16)

project(AOS)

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

set (AOS_BIN_DIR  ${CMAKE_CURRENT_BINARY_DIR})
set (AOS_TOP_DIR  ${CMAKE_CURRENT_SOURCE_DIR})  #  CMAKE_SOURCE_DIR
set (AOS_SRC_DIR  ${CMAKE_CURRENT_SOURCE_DIR}/src)

set (AOS_INC_DIRS ${AOS_TOP_DIR}/     ${AOS_SRC_DIR}/       )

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

configure_file     (${AOS_SRC_DIR}/aos_config.h.in             ${AOS_SRC_DIR}/aos_config.h)

file(GLOB         AOS_SRCS_LIST      RELATIVE ${AOS_TOP_DIR} "${AOS_SRC_DIR}/*.c*" "${AOS_SRC_DIR}/*.h*")
file(GLOB         AOS_APP_LIST        RELATIVE ${AOS_TOP_DIR} "${AOS_SRC_DIR}/*main.c*"  )
file(GLOB         AOS_SRCS_FILTER  RELATIVE ${AOS_TOP_DIR} "${AOS_SRC_DIR}/Log.c*"  )

file(GLOB         AOS_HDRS_LIST    RELATIVE ${AOS_TOP_DIR} ${AOS_SRC_DIR}/*.h)

source_group(TREE ${AOS_TOP_DIR}    FILES ${AOS_SRCS_LIST} )

list(REMOVE_ITEM  AOS_SRCS_LIST ${AOS_APP_LIST} ${AOS_SRCS_FILTER})

message("[INFO] AOS_SRCS_LIST:${AOS_SRCS_LIST}")

# include(cmake/find_lua.cmake)

if(CMAKE_HOST_SYSTEM_NAME MATCHES "Windows")
    set (sys_dep_libs            setupapi winmm imm32 version                                )
endif()

set (AOS_DEP_LIBS   ${LIBHIDAPI_LIBRARIES}      )

#set (AOS_DEP_DEFS    )

set                       (  AOS_STATIC               open_aos_static)
add_library               (${AOS_STATIC}   STATIC     ${AOS_SRCS_LIST})
target_compile_definitions(${AOS_STATIC}   PRIVATE    ${AOS_DEP_DEFS}      AOS_LIB_STATIC)
target_include_directories(${AOS_STATIC}   PUBLIC     ${AOS_INC_DIRS} )
target_link_directories   (${AOS_STATIC}   PUBLIC     ${AOS_LIB_DIRS} )
target_link_libraries     (${AOS_STATIC}   PUBLIC     ${AOS_DEP_LIBS}    ${sys_dep_libs}             )
if(MSVC)
    target_compile_options    (${AOS_STATIC}   PRIVATE     /Z7     /W4          )
endif()
set_target_properties     (${AOS_STATIC}   PROPERTIES CLEAN_DIRECT_OUTPUT 1     OUTPUT_NAME "open_aos"   )

set                       (  AOS_SHARED               open_aos_shared)
add_library               (${AOS_SHARED}   SHARED     ${AOS_SRCS_LIST})
target_compile_definitions(${AOS_SHARED}   PRIVATE    ${AOS_DEP_DEFS}     AOS_LIB_EXPORTS)
target_include_directories(${AOS_SHARED}   PUBLIC     ${AOS_INC_DIRS} )
target_link_directories   (${AOS_SHARED}   PUBLIC     ${AOS_LIB_DIRS} )
target_link_libraries     (${AOS_SHARED}   PUBLIC     ${AOS_DEP_LIBS}    ${sys_dep_libs}             ) #  ${sys_dep_libs}
if(MSVC)
    target_compile_options    (${AOS_SHARED}   PRIVATE     /Z7     /W4          )
endif()
set_target_properties     (${AOS_SHARED}   PROPERTIES CLEAN_DIRECT_OUTPUT 1     OUTPUT_NAME "open_aos"   )
set_target_properties     (${AOS_SHARED}   PROPERTIES PUBLIC_HEADER             "${AOS_HDRS_LIST}")

set                       (  AOS_APP                open_aos_app)
add_executable            (${AOS_APP}               ${AOS_APP_LIST} )
target_compile_definitions(${AOS_APP}   PRIVATE     ${AOS_DEP_DEFS} )
target_include_directories(${AOS_APP}   PUBLIC      ${AOS_INC_DIRS} )
target_link_directories   (${AOS_APP}   PUBLIC      ${AOS_LIB_DIRS} )
#target_link_libraries     (${AOS_APP}               ${AOS_STATIC}   )  # 
target_link_libraries     (${AOS_APP}               ${AOS_SHARED}   )  # must be REALSE

if(MSVC)
	set_target_properties     (${AOS_APP}   PROPERTIES		VS_DEBUGGER_ENVIRONMENT "PATH=%PATH%;${AOS_LIB_DIRS}"	)
endif()

SET(install_targets ${AOS_STATIC}    ${AOS_SHARED}    ${AOS_APP})
SET(install_hdr_dir include)

INSTALL(TARGETS ${install_targets}
        RUNTIME DESTINATION bin
        LIBRARY DESTINATION lib
        ARCHIVE DESTINATION lib
        PUBLIC_HEADER DESTINATION ${install_hdr_dir}
       )

install(FILES      ${AOS_HDRS_LIST} DESTINATION ${install_hdr_dir})
install(DIRECTORY  "inc_sub_dir"             DESTINATION ${install_hdr_dir} FILES_MATCHING PATTERN "*.h")