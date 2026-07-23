VHDL 多文件秒表工程
===================

文件说明
--------
1. display.vhd
   顶层文件，entity 名仍为 display，外部端口与原文件一致。

2. button_debounce.vhd
   两级同步 + 10 ms 消抖。按键默认低电平有效，每次按下输出一个脉冲。

3. stopwatch_core.vhd
   秒表计时模块。第一次按键开始并清零，第二次按键停止并保存结果。

4. display_scanner.vhd
   八位数码管扫描和显示数字选择。

5. seven_seg_decoder.vhd
   0～9 的共阳极七段码译码，并控制小数点。

加入 ISE 工程
------------
把五个 .vhd 文件全部加入同一个工程，然后将 display 设置为 Top Module。
推荐的编译层次应为：

    display
    ├── button_debounce
    ├── stopwatch_core
    ├── display_scanner
    └── seven_seg_decoder

注意
----
- 当前参数按 50 MHz 系统时钟设置。
- 若开发板时钟不是 50 MHz，请修改 display.vhd 中各模块的 CLK_FREQ_HZ。
- bt 按键按低电平有效处理。
- dig 和 seg 按低电平有效处理，与原程序编码一致。
- 分钟为 4 bit，计到 15 分 59.999 秒后回到 0。
