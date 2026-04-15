# ==========================================
# create_vivado_project.tcl
# Создание Vivado-проекта из файлов репозитория
# ==========================================

# Корневая папка репозитория:
# если скрипт лежит в FACT_ON_FPGA/scripts/,
# то корень проекта = на уровень выше
set repo_root [file normalize [file join [file dirname [info script]] ".."]]

# Имя проекта Vivado
set project_name "FACT_ON_FPGA"

# Куда Vivado создаст служебные файлы
set project_dir [file join $repo_root "vivado_project"]

# FPGA part
# !!! Замените на свою микросхему/плату !!!
# Пример для Nexys A7-100T:
set fpga_part "xc7a100tcsg324-1"

# -------------------------------
# Очистка старого проекта
# -------------------------------
if {[file exists $project_dir]} {
    file delete -force $project_dir
}

# -------------------------------
# Создание проекта
# -------------------------------
create_project $project_name $project_dir -part $fpga_part

set_property target_language Verilog [current_project]

# -------------------------------
# Добавление RTL
# -------------------------------
set rtl_files [glob -nocomplain [file join $repo_root "rtl" "*.v"]]
if {[llength $rtl_files] > 0} {
    add_files $rtl_files
} else {
    puts "WARNING: RTL files not found"
}

# -------------------------------
# Добавление constraints
# -------------------------------
set xdc_files [glob -nocomplain [file join $repo_root "constraints" "*.xdc"]]
if {[llength $xdc_files] > 0} {
    add_files -fileset constrs_1 $xdc_files
} else {
    puts "WARNING: XDC files not found"
}

# -------------------------------
# Добавление testbench / simulation files
# -------------------------------
set tb_files [glob -nocomplain [file join $repo_root "tb" "*.v"]]
if {[llength $tb_files] > 0} {
    add_files -fileset sim_1 $tb_files
} else {
    puts "WARNING: TB files not found"
}

# -------------------------------
# Установка top-модуля для synthesis
# -------------------------------
# !!! Замените при необходимости !!!
set_property top top_sevenseg_test [current_fileset]

# -------------------------------
# Установка top-модуля для simulation
# !!! Выберите один testbench !!!
# Например tb_FILTER или tb_SevenSegmentLED
# -------------------------------
set_property top tb_FILTER [get_filesets sim_1]

# -------------------------------
# Обновление порядка компиляции
# -------------------------------
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "Vivado project created successfully."
puts "Repository root: $repo_root"
puts "Project dir: $project_dir"