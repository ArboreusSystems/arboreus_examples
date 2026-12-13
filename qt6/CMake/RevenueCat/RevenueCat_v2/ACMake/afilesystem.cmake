# ----------------------------------------------------------
#  @doc
#  @notice ACMake file system functions
#
#  @copyright Arboreus (http://arboreus.systems)
#  @author Alexandr Kirilov (http://alexandr.kirilov.me)
#  @created 13/12/2026 at 12:00:00
# ----------------------------------------------------------

include_guard(GLOBAL)


# ----------------------------------------
# @fName fACreateSymlink
# @description Creates a symbolic link LINK pointing to TARGET.
#  The link stores a relative path (e.g. "../../Lib/file") computed from the
#  link's directory to the target. Missing parent directories of the link are
#  created. A symlink already existing at LINK (previously created) is removed
#  before the new one is created. A real file or directory at LINK is never
#  removed: configuration stops with an error instead.
#  Usage:
#   fACreateSymlink(
#   	TARGET <existing file or directory>
#   	LINK <symlink path>
#   )
# @arg TARGET Path of the existing file or directory to link to
#  (absolute, or relative to CMAKE_CURRENT_SOURCE_DIR)
# @arg LINK Path of the symlink to create
#  (absolute, or relative to CMAKE_CURRENT_SOURCE_DIR)
# @stdout STATUS message with the created link
# @stderr FATAL_ERROR if an argument is missing or unknown, the target is missing,
#  LINK is not a symlink, or creation fails

function(fACreateSymlink)

	cmake_parse_arguments(PARSE_ARGV 0 in
		""
		"TARGET;LINK"
		""
	)

	if(in_UNPARSED_ARGUMENTS)
		message(FATAL_ERROR "fACreateSymlink: unknown arguments: ${in_UNPARSED_ARGUMENTS}")
	endif()
	foreach(o_Argument IN ITEMS TARGET LINK)
		if(NOT in_${o_Argument})
			message(FATAL_ERROR "fACreateSymlink: missing argument ${o_Argument}")
		endif()
	endforeach()

	get_filename_component(o_Target "${in_TARGET}" ABSOLUTE BASE_DIR "${CMAKE_CURRENT_SOURCE_DIR}")
	get_filename_component(o_Link "${in_LINK}" ABSOLUTE BASE_DIR "${CMAKE_CURRENT_SOURCE_DIR}")
	get_filename_component(o_LinkDir "${o_Link}" DIRECTORY)

	if(NOT EXISTS "${o_Target}" AND NOT IS_SYMLINK "${o_Target}")
		message(FATAL_ERROR "fACreateSymlink: target does not exist: ${o_Target}")
	endif()

	if(IS_SYMLINK "${o_Link}")
		file(REMOVE "${o_Link}")
		if(IS_SYMLINK "${o_Link}")
			message(FATAL_ERROR "fACreateSymlink: can't remove existing symlink: ${o_Link}")
		endif()
	elseif(EXISTS "${o_Link}")
		message(FATAL_ERROR "fACreateSymlink: path exists and is not a symlink, not removing it: ${o_Link}")
	endif()

	file(MAKE_DIRECTORY "${o_LinkDir}")
	file(RELATIVE_PATH o_Relative "${o_LinkDir}" "${o_Target}")

	file(CREATE_LINK "${o_Relative}" "${o_Link}" RESULT o_Result SYMBOLIC)
	if(NOT o_Result EQUAL 0)
		message(FATAL_ERROR "fACreateSymlink: can't create symlink ${o_Link} -> ${o_Relative}: ${o_Result}")
	endif()

	message(STATUS "Created symlink: ${o_Link} -> ${o_Relative}")

endfunction()


# ----------------------------------------
# @fName fACreateSymlinksFromTarget
# @description Creates symlinks for every file or directory a library declares
#  in its target properties. The library sets two properties on its target:
#  a base directory property (absolute base directory of the files), and
#  a files property (list of paths relative to that base directory).
#  For each path P a symlink DESTINATION/P -> <base dir>/P is created
#  with fACreateSymlink (relative "../../" path, previously created symlink
#  removed first, missing parent directories created).
#  Usage:
#   fACreateSymlinksFromTarget(
#   	TARGET <library target>
#   	PROPERTY_BASE_DIR <base directory property name>
#   	PROPERTY_FILES <relative paths list property name>
#   	DESTINATION <directory>
#   )
# @arg TARGET Library target that declares the files
# @arg PROPERTY_BASE_DIR Name of the target property holding the base directory
# @arg PROPERTY_FILES Name of the target property holding the relative paths list
# @arg DESTINATION Directory to create the symlinks in
#  (absolute, or relative to CMAKE_CURRENT_SOURCE_DIR)
# @stdout STATUS message for every created link
# @stderr FATAL_ERROR if an argument, the target or a property is missing,
#  a path is absolute, or fACreateSymlink fails

function(fACreateSymlinksFromTarget)

	cmake_parse_arguments(PARSE_ARGV 0 in
		""
		"TARGET;PROPERTY_BASE_DIR;PROPERTY_FILES;DESTINATION"
		""
	)

	if(in_UNPARSED_ARGUMENTS)
		message(FATAL_ERROR "fACreateSymlinksFromTarget: unknown arguments: ${in_UNPARSED_ARGUMENTS}")
	endif()
	foreach(o_Argument IN ITEMS TARGET PROPERTY_BASE_DIR PROPERTY_FILES DESTINATION)
		if(NOT in_${o_Argument})
			message(FATAL_ERROR "fACreateSymlinksFromTarget: missing argument ${o_Argument}")
		endif()
	endforeach()

	if(NOT TARGET ${in_TARGET})
		message(FATAL_ERROR "fACreateSymlinksFromTarget: no such target: ${in_TARGET}")
	endif()

	get_target_property(o_BaseDir ${in_TARGET} ${in_PROPERTY_BASE_DIR})
	if(NOT o_BaseDir)
		message(FATAL_ERROR "fACreateSymlinksFromTarget: target ${in_TARGET} has no property ${in_PROPERTY_BASE_DIR}")
	endif()

	get_target_property(o_Files ${in_TARGET} ${in_PROPERTY_FILES})
	if(o_Files STREQUAL "o_Files-NOTFOUND")
		message(FATAL_ERROR "fACreateSymlinksFromTarget: target ${in_TARGET} has no property ${in_PROPERTY_FILES}")
	endif()

	get_filename_component(o_DestinationDir "${in_DESTINATION}" ABSOLUTE BASE_DIR "${CMAKE_CURRENT_SOURCE_DIR}")

	foreach(o_File IN LISTS o_Files)
		if(IS_ABSOLUTE "${o_File}")
			message(FATAL_ERROR "fACreateSymlinksFromTarget: path must be relative to ${in_PROPERTY_BASE_DIR}: ${o_File}")
		endif()
		fACreateSymlink(
			TARGET "${o_BaseDir}/${o_File}"
			LINK "${o_DestinationDir}/${o_File}"
		)
	endforeach()

endfunction()
