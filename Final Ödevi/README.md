 # RV32I Tek Çevrimli İşlemci

Bu klasör, BIL303 dönem sonu projesi için hazırlanan SystemVerilog dosyalarını içerir.

## Dosyalar

- `design.sv`: İşlemcinin alt modülleri ve `riscv_single_cycle` üst modülü.
- `testbench.sv`: Saat, reset, simülasyon ve sonuç kontrolleri.
- `program.mem`: Hocanın verdiği 9 komutluk test programı.

## EDA Playground

Projenin çalıştırılabilir bağlantısı:

[EDA Playground - RISC-V Single Cycle Processor](https://edaplayground.com/x/NRes
)
EDA Playground üzerinde çalıştırmak için:

1. Language bölümünden SystemVerilog seçilir.
2. `design.sv` Design alanına, `testbench.sv` Testbench alanına eklenir.
3. `program.mem` dosyası EDA Playground dosya alanına eklenir. `$readmemh` dosya adının tam olarak `program.mem` olduğundan emin olun.
4. Simülasyon çalıştırılır.
5. EPWave üzerinden `pc`, `instruction`, `alu_result`, `zero` ve alt modüllerin sinyalleri incelenir.

## Beklenen sonuçlar

- x1 = 10
- x2 = 6
- x3 = 16
- x4 = 4
- RAM byte adresi 4 (dizi indeksi 1) = 16
- x5 = 16
- beq dallanması nedeniyle x6 = 0
- x7 = 20

Not: RAM byte adresli kabul edildiği için byte adresi 4, `ram[addr[9:2]]` erişiminde dizi indeksi 1'e karşılık gelir.
