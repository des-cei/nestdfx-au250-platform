lassign $argv freq checkpoint reference
source [file join [file dirname [info script]] report_platform.tcl]
open_checkpoint $checkpoint
report_platform . "" 1 $freq
close_project

if {$reference ne ""} {
    pr_verify -initial $reference -additional [list $checkpoint] -full_check -file pr_verify.rpt
}
