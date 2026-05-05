set project_dir "C:/Users/DELL/Desktop/test666/qparser"
set report_dir [file join $project_dir reports]
set target_part "xc7a200tfbg676-2"

file mkdir $report_dir
cd [file join $project_dir rtl]

set cam_dir [file join $project_dir third_party xilinx_cam]

read_vhdl -library cam [file join $cam_dir cam_init_file_pack_xst.vhd]
read_vhdl -library cam [file join $cam_dir cam_pkg.vhd]
read_vhdl -library cam [list \
    [file join $cam_dir cam_input_ternary_ternenc.vhd] \
    [file join $cam_dir cam_input_ternary.vhd] \
    [file join $cam_dir cam_input.vhd] \
    [file join $cam_dir cam_decoder.vhd] \
    [file join $cam_dir cam_mem_srl16_wrcomp.vhd] \
    [file join $cam_dir cam_mem_srl16_ternwrcomp.vhd] \
    [file join $cam_dir cam_mem_srl16_block_word.vhd] \
    [file join $cam_dir cam_mem_srl16_block.vhd] \
    [file join $cam_dir cam_mem_srl16.vhd] \
    [file join $cam_dir dmem.vhd] \
    [file join $cam_dir cam_mem_blk_extdepth_prim.vhd] \
    [file join $cam_dir cam_mem_blk_extdepth.vhd] \
    [file join $cam_dir cam_mem_blk.vhd] \
    [file join $cam_dir cam_mem.vhd] \
    [file join $cam_dir cam_match_enc.vhd] \
    [file join $cam_dir cam_control.vhd] \
    [file join $cam_dir cam_regouts.vhd] \
    [file join $cam_dir cam_rtl.vhd] \
    [file join $cam_dir cam_top.vhd] \
]

read_vhdl [list \
    [file join $project_dir rtl qparser_pre_cam_core.vhd] \
    [file join $project_dir rtl qparser_short_cam_core.vhd] \
    [file join $project_dir rtl qparser_long0_cam_core.vhd] \
    [file join $project_dir rtl qparser_long1_cam_core.vhd] \
]

read_verilog [list \
    [file join $project_dir rtl qparser_header_bram.v] \
    [file join $project_dir rtl qparser_rule_bram.v] \
    [file join $project_dir rtl qparser_key_extractor.v] \
    [file join $project_dir rtl qparser_action_table.v] \
    [file join $project_dir rtl qparser_pre_tcam.v] \
    [file join $project_dir rtl qparser_short_tcam.v] \
    [file join $project_dir rtl qparser_long0_tcam.v] \
    [file join $project_dir rtl qparser_long1_tcam.v] \
    [file join $project_dir rtl qparser_final_resolver.v] \
    [file join $project_dir rtl qparser_phv_builder.v] \
    [file join $project_dir rtl qparser_hw_static_unified.v] \
]

read_xdc [file join $project_dir xdc qparser_hw_static.xdc]

synth_design -top qparser_hw_static_unified -part $target_part

report_utilization -file [file join $report_dir qparser_unified_utilization_synth_generic_7series.rpt]
report_timing_summary -file [file join $report_dir qparser_unified_timing_summary_synth_generic_7series.rpt]
report_high_fanout_nets -fanout_greater_than 16 -file [file join $report_dir qparser_unified_high_fanout_synth_generic_7series.rpt]

write_checkpoint -force [file join $report_dir qparser_unified_synth_generic_7series.dcp]
