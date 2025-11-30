#!/bin/bash

DIR=$1
NEW_USER=$2
ARCHIVE_NAME="files.tar.gz"
TARGET_DIR="/home/$NEW_USER"

#checking and clearing for previous directories with same name
[ -e "$DIR" ] && rm -rf "$DIR" && echo "Previous Directory "$DIR" is deleted"

#Making new Directory and 4 fies
mkdir "$DIR" && touch "$DIR"/main.c "$DIR"/main.h "$DIR"/hello.c "$DIR"/hello.h && \
echo "Directory "$DIR" and files are created"

#Loop and write in all files
for file in "$DIR"/*;do
	echo "this file is named $(basename "$file")" > "$file"
done && echo "Content written to all files."

echo "--- CHECKING CONTENTS BEFORE TAR ---"
ls -l "$DIR"
echo "------------------------------------"

#compressing and archiving directory
echo "compressing and archiving directory.."
tar -czf "$ARCHIVE_NAME" "$DIR" && echo "Directory compressed into "$ARCHIVE_NAME" "

#Move the tar file to the new user home directory (can't use cd to the new user home directory)
echo
echo "--------Moving tar file to "$NEW_USER" home directory--------"
echo

cp "./$ARCHIVE_NAME" "$TARGET_DIR"

#check if the new user home directory exists
if [ "$?" -eq 0 ];then
	# Copy the tar file, change directory, and then extract
	cd "$TARGET_DIR"
	tar -xzf "$ARCHIVE_NAME" && \
	echo "Archive copied to "$NEW_USER"'s and extracted successfully." && \

	# Clean up the archive file in the user's home directory
    	rm "$ARCHIVE_NAME";

else
	echo "Failed to copy to "$NEW_USER"'s home directory"
	echo "Changing directory permissions.."
	sudo chmod o+rwx /home/"$NEW_USER"
	cp "./$ARCHIVE_NAME" "$TARGET_DIR" && \
	cd "$TARGET_DIR" && \
	tar -xvf "$ARCHIVE_NAME" && \
	echo "Archive copied to "$NEW_USER"'s home directory and extracted successfully" && \
	rm "$ARCHIVE_NAME"
	exit 1
fi
