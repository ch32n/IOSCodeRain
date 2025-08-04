terminal international  
terminal special-character-bits 8  
terminal exec-character-bits 8  
terminal no editing
#
set chars [list ! @ # \$ % ^ & * ( ) = + \ | \] \[ / a b f g t p l m n b 1 2 3 4 5 6 7 8 9 0]
set charL [llength $chars]
#
proc clearScreen {} {
	puts "\033\[2J\033\[3J"
}
#
proc popData {R} {
	upvar 1 Pos PosTmp
	upvar 1 RainL RainLTmp
	upvar 1 ScreenH ScreenHTmp
	#
	set PosTmp($R) [expr {(int(rand()*$ScreenHTmp))/6}]
	set RainLTmp($R) [expr {(int(rand()*$ScreenHTmp/2))}]
	if {$RainLTmp($R) < 3} {set RainLTmp($R) 5}
	#
	return
}
#
proc main {ScreenW ScreenH} {
	global chars 
	
	set charL [llength $chars]
	#
	clearScreen
	#
	array set Pos {}
	array set RainL {}
	#
	for {set R 0} {$R <= $ScreenW} {incr R [expr {int(rand()*4)}]} {
		popData $R
	}
	#
	set Indx 1
	#
	while {$Indx < 300} {
		#
		set data {}
		#
		foreach Pos_ [array names Pos] {
			# MAKE DATA
			set PosTmp $Pos($Pos_)
			set RowTmp [lindex [split $Pos_ .] 0]
			set RainLTmp $RainL($Pos_)
			#
			#
			set Space [expr {$ScreenH - $PosTmp}]
			if {$Space >= $RainLTmp} {
				set Start [expr {$PosTmp - $RainLTmp}]
				#
				if {$Start < 0} {
					set IndxTmp [expr {abs($Start)}]
				} else {
					set IndxTmp 1
				}
			} else {
				set IndxTmp [expr {$RainLTmp - $Space}]
			}			
			#
			while {$IndxTmp <= $RainLTmp} {
				#
				if {$IndxTmp == $RainLTmp} {
					set Rand [expr {int(rand()*2)}]
					set R [expr {int(rand()*$charL)}]
					set char [lindex $chars $R]
					if {$Rand} {
						append data "\u001b\[[expr {$PosTmp + $IndxTmp}];[set RowTmp]H\u001b\[38;5;255m$char"
					} else {
						append data "\u001b\[[expr {$PosTmp + $IndxTmp}];[set RowTmp]H\u001b\[38;5;46m$char"
					}
					incr IndxTmp
				} elseif {$IndxTmp > 3} {
					while {$IndxTmp < $RainLTmp} {
						set R [expr {int(rand()*$charL)}]
						set char [lindex $chars $R]
						append data "\u001b\[[expr {$PosTmp + $IndxTmp}];[set RowTmp]H\u001b\[38;5;46m$char"
						incr IndxTmp
					}
				} else {
					while {$IndxTmp <= 3} {
						set R [expr {int(rand()*$charL)}]
						set char [lindex $chars $R]
						append data "\u001b\[[expr {$PosTmp + $IndxTmp}];[set RowTmp]H\u001b\[38;5;22m$char"
						incr IndxTmp			
					}
				}
			}	
			#
			#
			#
			# END OF DATA
			
			
			incr Pos($Pos_)
			#
			if {[expr {int(rand()*30)}] > 22} {
				incr RainL($Pos_) -1
			}
			#
			if {($Pos($Pos_) == $ScreenH) || ($RainL($Pos_) == 0)} {
				set Pos($Pos_) [expr {(int(rand()*$ScreenH))/6}]
				set RainL($Pos_) [expr {(int(rand()*$ScreenH/2))}]
				if {$RainL($Pos_) < 3} {set RainL($Pos_) 5}
			}
		}
		#
		puts -nonewline "\033\[2J\033\[3J$data"
		flush stdout
		#
		incr Indx
	}
	#
	clearScreen
	return
}
#
# main [lindex $argv 0] [lindex $argv 1]