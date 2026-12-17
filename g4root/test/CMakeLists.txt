# CMake Configuration file for G4Root test

#---Adding the OpNovice subdirectory explicitly

cmake_minimum_required(VERSION 3.16...3.27)


set(CMAKE_MODULE_PATH
    ${Geant4VMC_DIR}/Modules
    ${Geant3_DIR}/Modules
    ${CMAKE_MODULE_PATH})

add_subdirectory(OpNovice)

add_executable(testG4RootNavigator testG4RootNavigator.cxx)
target_link_libraries(testG4RootNavigator PRIVATE g4root)

#add_custom_target(all DEPENDS OpNovice)
