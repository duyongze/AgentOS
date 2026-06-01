set(LUA_DEP_DEFS      LUA_STATIC)

if(NOT TARGET LUA::LUA)
    set(LIBNAME      lua)
    set(LIB_DIR_NAME lua)

    if("$ENV{HomeDir}" STREQUAL "")
        if(CMAKE_HOST_SYSTEM_NAME MATCHES "Linux")
            set(ALL_LIB_HOME_DIR ${CMAKE_CURRENT_LIST_DIR}/../out/linux)
        elseif(CMAKE_HOST_SYSTEM_NAME MATCHES "Windows")
            set(ALL_LIB_HOME_DIR ${CMAKE_CURRENT_LIST_DIR}/../out/windows)
            string(REPLACE "/" "\\" ALL_LIB_HOME_DIR "${ALL_LIB_HOME_DIR}")
        else()
            message("current platform: unkonw ") 
        endif()
    else()
        set(ALL_LIB_HOME_DIR "$ENV{HomeDir}")
    endif()

    file(TO_CMAKE_PATH "${ALL_LIB_HOME_DIR}" ALL_LIB_HOME_DIR)


    set(LUA_SUFFIX     "$<IF:$<CONFIG:Debug>,d,$<IF:$<CONFIG:RelWithDebInfo>,r,>>")


    set(LUA_ROOT_DIR     ${ALL_LIB_HOME_DIR}/${LIB_DIR_NAME}_$<CONFIG>)
    set(LUA_ROOT_DIR     ${ALL_LIB_HOME_DIR}/${LIB_DIR_NAME})

    set(LUA_INCLUDE_DIR  ${LUA_ROOT_DIR}/include)
    set(LUA_LIBRARY_DIR  ${LUA_ROOT_DIR}/lib)

    set(LUA_INCLUDE_DIRS ${LUA_ROOT_DIR}/include)
    set(LUA_LIBRARY_DIRS ${LUA_ROOT_DIR}/lib)

    set(LUA_RUNTIME_DIRS ${LUA_ROOT_DIR}/bin)

    set(LUA_LIBRARY      LUA_static${LUA_SUFFIX})
    set(LUA_LIBRARIES    LUA_static${LUA_SUFFIX})

    add_library           (LUA_SHARED     SHARED        IMPORTED)
    set_target_properties (LUA_SHARED     PROPERTIES  
        IMPORTED_LOCATION                               "${LUA_LIBRARY_DIR}/${LUA_LIBRARY}"
        INTERFACE_INCLUDE_DIRECTORIES                   "${LUA_INCLUDE_DIR}"
    )

    add_library           (LUA_STATIC     STATIC        IMPORTED)
    set_target_properties (LUA_STATIC     PROPERTIES
        IMPORTED_LOCATION                               "${LUA_LIBRARY_DIR}/${LUA_LIBRARY}"
        INTERFACE_INCLUDE_DIRECTORIES                   "${LUA_INCLUDE_DIR}"
    )

    add_library           (LUA::LUA       STATIC        IMPORTED)
    set_target_properties (LUA::LUA       PROPERTIES
        IMPORTED_LOCATION                               "${LUA_LIBRARY_DIR}/${LUA_LIBRARY}"
        INTERFACE_INCLUDE_DIRECTORIES                   "${LUA_INCLUDE_DIR}"
    )
endif()

include_directories(${LIBLUA_INCLUDE_DIRS})
link_directories   (${LIBLUA_LIBRARY_DIRS})

message("CMAKE_CURRENT_LIST_FILE = ${CMAKE_CURRENT_LIST_FILE}") 
message("    LUA_ROOT_DIR        = ${LUA_ROOT_DIR}           ") 
message("    LUA_INCLUDE_DIR     = ${LUA_INCLUDE_DIR}        ") 
message("    LUA_LIBRARY_DIR     = ${LUA_LIBRARY_DIR}        ") 
message("    LUA_INCLUDE_DIRS    = ${LUA_INCLUDE_DIRS}       ") 
message("    LUA_LIBRARY_DIRS    = ${LUA_LIBRARY_DIRS}       ") 
message("    LUA_RUNTIME_DIRS    = ${LUA_RUNTIME_DIRS}       ") 
message("    LUA_LIBRARIES       = ${LUA_LIBRARIES}          ") 