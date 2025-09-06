cmake_minimum_required(VERSION 3.1...3.5)
project(kit-pov-stack C ASM)

set(SOURCE_FILES
  src/main.c
  src/version.c
  src/reference.c
  src/asmver.S
)

add_executable(${PROJECT_NAME} ${SOURCE_FILES})
target_link_libraries(${PROJECT_NAME} m)
