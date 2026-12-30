if(WITH_EXTERNAL_BRANDING)
    include(FetchContent)

    if(NOT WITH_EXTERNAL_BRANDING_TAG)
        set(WITH_EXTERNAL_BRANDING_TAG "master")
    endif()

    FetchContent_Declare(branding
            GIT_REPOSITORY ${WITH_EXTERNAL_BRANDING}
            GIT_TAG ${WITH_EXTERNAL_BRANDING_TAG}
    )
    FetchContent_MakeAvailable(branding)

    set(OEM_THEME_DIR ${branding_SOURCE_DIR} CACHE STRING "The directory containing a custom theme")
else()
    if (EXISTS "${PROJECT_SOURCE_DIR}/branding")
        set(OEM_THEME_DIR "${PROJECT_SOURCE_DIR}/branding" CACHE STRING "The directory containing a custom theme")
    else()
        set(OEM_THEME_DIR "${PROJECT_SOURCE_DIR}/src/resources/" CACHE STRING "Define directory containing a custom theme")
    endif()
endif()

if (EXISTS "${OEM_THEME_DIR}/OEM.cmake")
    include("${OEM_THEME_DIR}/OEM.cmake")
    if (DEFINED WITHOUT_AUTO_UPDATER)
        set(WITH_AUTO_UPDATER OFF)
        MESSAGE(STATUS "Branding: WITHOUT_AUTO_UPDATER was defined in the theme and therefore the auto updater has been disabled")
    endif ()

else()
    include ("${CMAKE_CURRENT_LIST_DIR}/OWNCLOUD.cmake")
endif()

message(STATUS "Branding: ${APPLICATION_NAME}")

# Diese Werte landen unverändert in C++, Windows-Ressourcen, Xcode-Einstellungen und im Installer.
# Zeichen, die dort als Code gelesen werden, brechen den Bau deshalb hier ab.
foreach(_branding_value
        APPLICATION_NAME APPLICATION_SHORTNAME APPLICATION_EXECUTABLE APPLICATION_ICON_NAME
        APPLICATION_VENDOR APPLICATION_VENDOR_DISPLAY APPLICATION_DOMAIN APPLICATION_REV_DOMAIN
        APPLICATION_UPDATE_URL APPLICATION_VIRTUALFILE_SUFFIX CRASHREPORTER_SUBMIT_URL)
    if("${${_branding_value}}" MATCHES "[\"\\$`\r\n]")
        message(FATAL_ERROR "Branding: ${_branding_value} must not contain quotes, backslashes, dollar signs, backticks or line breaks: ${${_branding_value}}")
    endif()
endforeach()

set(APPLICATION_REV_DOMAIN_INSTALLER ${APPLICATION_REV_DOMAIN})

# need this logic to not mess with re/uninstallations via macosx.pkgproj
if(${APPLICATION_REV_DOMAIN} STREQUAL "com.owncloud.desktopclient")
    set(APPLICATION_REV_DOMAIN_INSTALLER "com.ownCloud.client")
else()
    set(APPLICATION_REV_DOMAIN_INSTALLER ${APPLICATION_REV_DOMAIN})
endif()

# For usage in XML files we preprocess
string(REPLACE "&" "&amp;" APPLICATION_NAME_XML_ESCAPED "${APPLICATION_NAME}")
string(REPLACE "<" "&lt;" APPLICATION_NAME_XML_ESCAPED "${APPLICATION_NAME_XML_ESCAPED}")
string(REPLACE ">" "&gt;" APPLICATION_NAME_XML_ESCAPED "${APPLICATION_NAME_XML_ESCAPED}")

if (NOT DEFINED APPLICATION_VENDOR_DISPLAY)
    set(APPLICATION_VENDOR_DISPLAY "${APPLICATION_VENDOR}")
endif()
string(REPLACE "&" "&amp;" APPLICATION_VENDOR_DISPLAY_XML_ESCAPED "${APPLICATION_VENDOR_DISPLAY}")
string(REPLACE "<" "&lt;" APPLICATION_VENDOR_DISPLAY_XML_ESCAPED "${APPLICATION_VENDOR_DISPLAY_XML_ESCAPED}")
string(REPLACE ">" "&gt;" APPLICATION_VENDOR_DISPLAY_XML_ESCAPED "${APPLICATION_VENDOR_DISPLAY_XML_ESCAPED}")

if (NOT DEFINED LINUX_PACKAGE_SHORTNAME)
    set(LINUX_PACKAGE_SHORTNAME "${APPLICATION_SHORTNAME}")
endif()

if (NOT DEFINED PACKAGE)
    set(PACKAGE "${LINUX_PACKAGE_SHORTNAME}-client")
endif()

if(NOT CRASHREPORTER_EXECUTABLE)
    set(CRASHREPORTER_EXECUTABLE "${APPLICATION_EXECUTABLE}_crash_reporter")
endif()


include("${CMAKE_CURRENT_LIST_DIR}/VERSION.cmake")
