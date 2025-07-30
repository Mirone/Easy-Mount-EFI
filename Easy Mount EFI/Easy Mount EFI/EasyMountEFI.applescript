--
--  AppDelegate.applescript
--  EFI Mounter Pro
--
--  Created by Mirone on 24/10/21.
--
--
script AppDelegate
	property parent : class "NSObject"
	property myPopUp : missing value
	property myTextView : missing value
	property labelRunning : missing value
	property labelDone : missing value
	property progressIndicator : missing value
	property theWindow : missing value
	property statusItem : missing value
	property statusMenu : missing value
	property lastMountedPartitionID : missing value
	property launchAtLoginMenuItem : missing value
	
	on runShell(cmd)
		try
			return do shell script cmd
		on error
			return ""
		end try
	end runShell
	
	on runShellWithAdmin(cmd)
		return do shell script cmd with administrator privileges
	end runShellWithAdmin
	
	on isPartitionMounted(partitionID)
		try
			return (runShell("diskutil info /dev/" & partitionID & " | grep 'Mounted:' | awk '{print $2}'")) is "Yes"
		on error
			display alert "Easy Mount EFI" message "Error checking partition status."
			return false
		end try
	end isPartitionMounted
	
	on getField(keyName, infoList)
		repeat with lineText in infoList
			if lineText starts with (keyName & ":") then
				return trim(text ((offset of ":" in lineText) + 1) thru -1 of lineText)
			end if
		end repeat
		return ""
	end getField
	
	on trim(txt)
		set txt to txt as text
		runShell("echo " & quoted form of txt & " | sed 's/^ *//;s/ *$//'")
	end trim
	
	on getPartitionInfo(partitionID)
		set shellCmd to "diskutil info /dev/" & partitionID & " | sed -n '
		/Removable Media/ s/^.*: */Removable Media: /p
		/Partition Type/ s/^.*: */Partition Type: /p
		/Volume Name/ s/^.*: */Volume Name: /p
		/Volume UUID/ s/^.*: */Volume UUID: /p
		/Protocol/ s/^.*: */Protocol: /p
		/Mounted/ s/^.*: */Mounted: /p
		/Disk Size/ {
		s/^.*: *\\([0-9.]* MB\\).*/Disk Size: \\1/p
		}
		/Mount Point/ s/^.*: */Mount Point: /p
		'"
		set diskInfo to runShell(shellCmd)
		set infoList to paragraphs of diskInfo
		
		script PartitionInfo
			property removableMedia : getField("Removable Media", infoList)
			property partitionType : getField("Partition Type", infoList)
			property volumeName : getField("Volume Name", infoList)
			property volumeUUID : getField("Volume UUID", infoList)
			property protocol : getField("Protocol", infoList)
			property mounted : getField("Mounted", infoList)
			property diskSize : getField("Disk Size", infoList)
			property mountPoint : getField("Mount Point", infoList)
		end script
		
		return PartitionInfo
	end getPartitionInfo
	
	on applicationWillFinishLaunching:aNotification
		findEFI()
		showPartitionDetails()
		
		tell current application's NSWorkspace's sharedWorkspace's notificationCenter
			its addObserver:me selector:"volumeMounted:" |name|:(current application's NSWorkspaceDidMountNotification) object:(missing value)
			its addObserver:me selector:"volumeUnmounted:" |name|:(current application's NSWorkspaceDidUnmountNotification) object:(missing value)
		end tell
		
		set statusItem to current application's NSStatusBar's systemStatusBar()'s statusItemWithLength:(current application's NSVariableStatusItemLength)
		set statusImage to current application's NSImage's imageNamed:"StatusBarIcon"
		statusImage's setTemplate:true
		statusItem's setImage:statusImage
		statusItem's setHighlightMode:true
		
		set statusMenu to current application's NSMenu's alloc()'s initWithTitle:"Easy Mount EFI"
		statusMenu's addItemWithTitle:"About Easy Mount EFI" action:"aboutEasyMountEFI:" keyEquivalent:""
        statusMenu's addItemWithTitle:"Check For Updates..." action:"checkForUpdates:" keyEquivalent:""
		statusMenu's addItem:(current application's NSMenuItem's separatorItem())
		statusMenu's addItemWithTitle:"Show Easy Mount EFI" action:"openApp:" keyEquivalent:""
		statusMenu's addItemWithTitle:"Mount EFI" action:"mountEFI:" keyEquivalent:""
		statusMenu's addItemWithTitle:"Unmount EFI" action:"unMountEFI:" keyEquivalent:""
		statusMenu's addItem:(current application's NSMenuItem's separatorItem())
		
		-- Dynamic creation and reference to the "Launch at Login" menu item
		set launchAtLoginMenuItem to current application's NSMenuItem's alloc()'s initWithTitle:"Launch at Login" action:"launchAtLogin:" keyEquivalent:""
		statusMenu's addItem:launchAtLoginMenuItem
		
		statusMenu's addItemWithTitle:"Quit" action:"terminate:" keyEquivalent:"q"
		statusItem's setMenu:statusMenu
		
		-- Updates the title based on the .plist
		set plistDestination to "/Library/LaunchAgents/com.Mirone.EasyMountEFI.plist"
		try
			set plistExists to (do shell script "test -e " & quoted form of plistDestination & "; echo $?") is "0"
		on error
			set plistExists to false
		end try
		
		if plistExists then
			launchAtLoginMenuItem's setState:(current application's NSControlStateValueOn)
		else
			launchAtLoginMenuItem's setState:(current application's NSControlStateValueOff)
		end if
	end applicationWillFinishLaunching:
	
	on openApp:sender
		theWindow's makeKeyAndOrderFront:me
		current application's NSApp's activateIgnoringOtherApps:true
	end openApp:
	
	on aboutEasyMountEFI:sender
		current application's NSApp's orderFrontStandardAboutPanel:me
	end aboutEasyMountEFI:

    on checkForUpdates:sender
        set sparkleUpdater to current application's SUUpdater's sharedUpdater()
        sparkleUpdater's checkForUpdates:me
    end checkForUpdates:

	
	on choosePartitionWithAlert(theTitle, efiItems)
		set alert to current application's NSAlert's alloc()'s init()
		alert's setMessageText:theTitle
		alert's setInformativeText:"Select an EFI partition."
		set popUpButton to current application's NSPopUpButton's alloc()'s initWithFrame:(current application's NSMakeRect(0, 0, 300, 30))
		popUpButton's addItemsWithTitles:efiItems
		alert's setAccessoryView:popUpButton
		alert's addButtonWithTitle:"OK"
		alert's addButtonWithTitle:"Cancel"
		set response to alert's runModal()
		if response is current application's NSAlertFirstButtonReturn then
			return (popUpButton's titleOfSelectedItem() as string)
		else
			return ""
		end if
	end choosePartitionWithAlert
	
	on mountEFI:sender
		findEFI()
		set allItems to myPopUp's itemTitles() as list
		if (count of allItems) > 1 then
			set selectedPartition to choosePartitionWithAlert("Mount EFI Partition:", allItems)
			if selectedPartition is not "" then mountPartition(selectedPartition)
		else
			mountPartition(item 1 of allItems)
		end if
	end mountEFI:
	
	on unMountEFI:sender
		findEFI()
		set allItems to myPopUp's itemTitles() as list
		if (count of allItems) > 1 then
			set selectedPartition to choosePartitionWithAlert("Unmount EFI Partition:", allItems)
			if selectedPartition is not "" then unmountPartition(selectedPartition)
		else
			unmountPartition(item 1 of allItems)
		end if
	end unMountEFI:
	
	on mountEFIFromUI:sender
		updateUI("running")
		delay 0.1
		set selectedPartition to (myPopUp's titleOfSelectedItem()) as string
		if selectedPartition is not "" then
			mountPartition(selectedPartition)
		else
			display alert "Easy Mount EFI" message "No EFI partition selected."
		end if
	end mountEFIFromUI:
	
	on unMountEFIFromUI:sender
		updateUI("running")
		delay 0.1
		set selectedPartition to (myPopUp's titleOfSelectedItem()) as string
		if selectedPartition is not "" then
			unmountPartition(selectedPartition)
		else
			display alert "Easy Mount EFI" message "No EFI partition selected."
		end if
	end unMountEFIFromUI:
	
	on mountPartition(partition)
		set partitionID to word 1 of partition
		if not isPartitionMounted(partitionID) then
			try
				runShellWithAdmin("diskutil mount /dev/" & partitionID)
				updateUI("done")
				showPartitionDetails()
				set openEFI to runShell("diskutil info /dev/" & partitionID & " | sed -n 's/.*Mount Point: *//p'")
				
				display alert "Partition Mounted Successfully!" message Â
					"The partition was successfully mounted. Would you like to open it in Finder?" buttons Â
					{"Cancel", "Open"} default button 2
				
				set response to button returned of the result
				if response is "Open" then
					runShell("open " & quoted form of POSIX path of openEFI)
				else
					return
				end if
			on error errMsg number errNum
				updateUI("error")
				if errNum is not -128 then
					display alert "Error mounting partition" message errMsg
				end if
			end try
		else
			updateUI("error")
			display alert "Easy Mount EFI" message "The partition is already mounted."
		end if
	end mountPartition
	
	on unmountPartition(partition)
		set partitionID to word 1 of partition
		if isPartitionMounted(partitionID) then
			try
				runShellWithAdmin("umount -fv /dev/" & partitionID)
				display alert "Easy Mount EFI" message "Partition successfully unmounted!" giving up after 2
				updateUI("done")
				showPartitionDetails()
			on error errMsg number errNum
				updateUI("error")
				if errNum is not -128 then
					display alert "Error unmounting partition" message errMsg
				end if
			end try
		else
			updateUI("error")
			display alert "Easy Mount EFI" message "The partition is already unmounted."
		end if
	end unmountPartition
	
	on updateUI(status)
		if status is "running" then
			progressIndicator's setHidden:false
			progressIndicator's startAnimation:me
			labelRunning's setHidden:false
		else if status is "done" then
			progressIndicator's stopAnimation:me
			progressIndicator's setHidden:true
			labelRunning's setHidden:true
			labelDone's setHidden:false
			delay 0.2
			labelDone's setHidden:true
		else if status is "error" then
			progressIndicator's stopAnimation:me
			progressIndicator's setHidden:true
			labelRunning's setHidden:true
			labelDone's setHidden:true
		end if
	end updateUI
	
	on showPartitionDetails()
		set selectedPartition to (myPopUp's titleOfSelectedItem()) as string
		if selectedPartition is "" then return
		set partitionID to word 1 of selectedPartition
		set info to getPartitionInfo(partitionID)
		
		set bootloader to ""
		
		if info's mounted is "Yes" then
			set mountPoint to info's mountPoint
			set hasOC to runShell("if [ -d " & quoted form of (mountPoint & "/EFI/OC") & " ]; then echo yes; fi")
			set hasClover to runShell("if [ -d " & quoted form of (mountPoint & "/EFI/CLOVER") & " ]; then echo yes; fi")
			
			if hasOC is "yes" then
				set bootloader to "OpenCore"
			else if hasClover is "yes" then
				set bootloader to "Clover"
			else
				set bootloader to "Not Found"
			end if
		end if
		
		set outputText to "Removable Media: " & (info's removableMedia) & return & Â
			"Partition Type: " & (info's partitionType) & return & Â
			"Volume Name: " & (info's volumeName) & return & Â
			"Protocol: " & (info's protocol) & return & Â
			"Mounted: " & (info's mounted) & return & Â
			"Disk Size: " & (info's diskSize) & return & Â
			"Volume UUID: " & (info's volumeUUID) & return & Â
			"Mount Point: " & (info's mountPoint) & return & Â
			"Bootloader: " & bootloader
		
		myTextView's setString:outputText
	end showPartitionDetails
	
	on findEFI()
		set {identifiers, popupItems} to {{}, {}}
		try
			set efiList to paragraphs of (runShell("diskutil list | grep 'EFI' | grep -E -o 'disk[0-9]+s[0-9]+'"))
			repeat with aPartition in efiList
				set aDisk to runShell("diskutil list " & aPartition)
				if aDisk does not contain "disk image" then
					set baseDisk to text 1 thru -3 of aPartition
					set mediaName to runShell("system_profiler SPStorageDataType | grep -A 10 " & quoted form of baseDisk & Â
						" | grep 'Media Name:' | awk -F': ' '{print $2}' | tr -d ''")
					if mediaName is "" then set mediaName to "Unnamed"
					set displayName to aPartition & " : " & mediaName
					set end of popupItems to displayName
					set end of identifiers to aPartition
				end if
			end repeat
			myPopUp's removeAllItems()
			myPopUp's addItemsWithTitles:popupItems
		on error errmess
			display alert "Error finding EFI partitions" message errmess
		end try
	end findEFI
	
	on launchAtLogin:sender
		set plistDestination to "/Library/LaunchAgents/com.Mirone.EasyMountEFI.plist"
		set plistExists to false
		try
			set plistExists to (do shell script "test -e " & quoted form of plistDestination & "; echo $?") is "0"
		end try
		
		if plistExists then
			try
				set deleteCommand to "rm " & quoted form of plistDestination
				runShellWithAdmin(deleteCommand)
				display alert "Easy Mount EFI" message "Launch at login has been successfully disabled." giving up after 2
			on error errMsg number errNum
				if errNum is -128 then return
				display alert "Easy Mount EFI" message "Failed to remove the Launch Agent file: " & errMsg
			end try
		else
			set plistPath to POSIX path of (path to resource "com.Mirone.EasyMountEFI.plist")
			set copyCommand to "cp -R " & quoted form of plistPath & " " & quoted form of "/Library/LaunchAgents"
			try
				runShellWithAdmin(copyCommand)
				display alert "Easy Mount EFI" message "Launch at login has been successfully enabled." giving up after 2
			on error errMsg number errNum
				if errNum is -128 then return
				display alert "Easy Mount EFI" message "Failed to copy the Launch Agent file: " & errMsg
			end try
		end if
		
		try
			set plistExists to (do shell script "test -e " & quoted form of plistDestination & "; echo $?") is "0"
		on error
			set plistExists to false
		end try
		
		if plistExists then
			launchAtLoginMenuItem's setState:(current application's NSControlStateValueOn)
		else
			launchAtLoginMenuItem's setState:(current application's NSControlStateValueOff)
		end if
	end launchAtLogin:
	
	on volumeMounted:aNotification
		findEFI()
	end volumeMounted:
	
	on volumeUnmounted:aNotification
		findEFI()
	end volumeUnmounted:
	
	on applicationShouldTerminate:sender
		return current application's NSTerminateNow
	end applicationShouldTerminate:
	
	on applicationShouldTerminateAfterLastWindowClosed:sender
		return false
	end applicationShouldTerminateAfterLastWindowClosed:
	
	on applicationShouldHandleReopen:theSendingApp hasVisibleWindows:openWindowFlag
		return false
	end applicationShouldHandleReopen:hasVisibleWindows:
	
	on popUpChanged:sender
		showPartitionDetails()
	end popUpChanged:
end script
