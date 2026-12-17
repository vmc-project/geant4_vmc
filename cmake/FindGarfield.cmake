#------------------------------------------------
# The Virtual Monte Carlo packages
# Copyright (C) 2015 Ivana Hrivnacova
# All rights reserved.
#
# For the licensing terms see geant4_vmc/LICENSE.
# Contact: root-vmc@cern.ch
#-------------------------------------------------

# - Try to find Garfield++ instalation
# This module sets up Garfield information
# It defines:
# Garfield_FOUND          If Garfiled++ is found
# Garfield_INCLUDE_DIRS   PATH to the include directories
# Garfield_LIBRARIES      the libraries needed to use Garfield++

#message(STATUS "Looking for Garfield ...")

# Alternative paths which can be defined by user
set(Garfield_DIR "" CACHE PATH "Directory where Garfield is installed")
set(Garfield_SRC_DIR "" CACHE PATH "Directory for Garfield sources")
set(Garfield_INC_DIR "" CACHE PATH "Alternative directory for Garfield Heed includes")
set(Garfield_HEED_INC_DIR "" CACHE PATH "Alternative directory for Garfield Heed includes")
set(Garfield_LIB_DIR "" CACHE PATH "Alternative directory for Garfield libraries")

# Prefer the installed package, which supplies the public includes and all
# transitive libraries without requiring headers from the Heed source tree.
set(_Garfield_ROOT_HINT "${Garfield_DIR}")
function(_geant4vmc_find_garfield_config)
  set(_prefix "${Garfield_DIR}")
  if(EXISTS "${_prefix}/GarfieldConfig.cmake")
    get_filename_component(_prefix "${_prefix}/../../.." ABSOLUTE)
  endif()
  list(PREPEND CMAKE_PREFIX_PATH "${_prefix}" "$ENV{GARFIELD_INSTALL}" "$ENV{GARFIELD_HOME}")
  find_package(Garfield CONFIG QUIET)
  if(Garfield_FOUND AND TARGET Garfield::Garfield)
    get_target_property(_includes Garfield::Garfield INTERFACE_INCLUDE_DIRECTORIES)
    # The VMC example also supports older Garfield headers without the
    # Garfield/ prefix in its include directives.
    foreach(_include IN LISTS _includes)
      if(EXISTS "${_include}/Garfield/Sensor.hh")
        list(APPEND _includes "${_include}/Garfield")
      endif()
    endforeach()
    list(REMOVE_DUPLICATES _includes)
    set(Garfield_INCLUDE_DIRS "${_includes}" PARENT_SCOPE)
    set(Garfield_LIBRARIES Garfield::Garfield PARENT_SCOPE)
    set(Garfield_FOUND TRUE PARENT_SCOPE)
  endif()
endfunction()
set(Garfield_FOUND FALSE)
_geant4vmc_find_garfield_config()
if(Garfield_FOUND)
  return()
endif()
# Retain the legacy installation-prefix hint if no package config was found.
set(Garfield_DIR "${_Garfield_ROOT_HINT}" CACHE PATH "Directory where Garfield is installed" FORCE)

find_path(Garfield_INCLUDE_DIR Sensor.hh
          HINTS ${Garfield_DIR}/include/Garfield ${Garfield_INC_DIR}
          $ENV{GARFIELD_HOME}/Include)
#message(STATUS Garfield_INCLUDE_DIR ${Garfield_INCLUDE_DIR})

find_path(Garfield_HEED_INCLUDE_DIR NAMES HeedFieldMap.h HeedFieldMap.hh
          HINTS ${Garfield_SRC_DIR}/Heed ${Garfield_HEED_INC_DIR}
          $ENV{GARFIELD_HOME}/Heed)
#message(STATUS Garfield_HEED_INCLUDE_DIR ${Garfield_HEED_INCLUDE_DIR})
set(Garfield_INCLUDE_DIRS ${Garfield_INCLUDE_DIR} ${Garfield_HEED_INCLUDE_DIR})

find_library(Garfield_LIBRARIES NAMES Garfield
	         HINTS ${Garfield_DIR}/lib ${Garfield_LIB_DIR}
             HINTS $ENV{GARFIELD_HOME}/Library)
#message(STATUS Garfield_LIBRARIES ${Garfield_LIBRARIES})

#if (${Garfield_LIBRARY_DIR})
#  set (Garfield_LIBRARIES -L${Garfield_LIBRARY_DIR} -lGarfield)
#endif()

if (Garfield_INCLUDE_DIRS AND Garfield_LIBRARIES)
  set (Garfield_FOUND TRUE)
endif()

if (Garfield_FOUND)
  if (NOT Garfield_FIND_QUIETLY)
      message(STATUS "Found Garfield includes in ${Garfield_INCLUDE_DIRS}")
      message(STATUS "Found Garfield libraries ${Garfield_LIBRARIES}")
  endif (NOT Garfield_FIND_QUIETLY)
else(Garfield_FOUND)
  if (Garfield_FIND_REQUIRED)
    message(FATAL_ERROR "Garfield required, but not found")
  endif (Garfield_FIND_REQUIRED)
endif(Garfield_FOUND)

# Make variables changeble to the advanced user
mark_as_advanced(Garfield_INCLUDE_DIRS)
mark_as_advanced(Garfield_LIBRARIES)
mark_as_advanced(Garfield_LIBRARY_DIR)
