
# Ma nguon 3 -- bao cao cuoi ngay (du lieu va main)
.data
aqi:    .word  62,  58,  55,  52,  50,  57,  78, 112, 135, 128, 195,  92
        .word  85,  80,  83,  95, 118, 152, 168, 155, 131, 108,  88,  70
cnt:    .word  0, 0, 0, 0, 0, 0
n1:     .asciiz "Tot"
n2:     .asciiz "Trung binh"
n3:     .asciiz "Kem"
n4:     .asciiz "Xau"
n5:     .asciiz "Rat xau"
n6:     .asciiz "Nguy hai"
colon:  .asciiz ": "
hrs:    .asciiz " gio\n"
mbad:   .asciiz "Tu muc Kem tro len: "
m1:     .asciiz "Cao nhat: "
m2:     .asciiz " luc "
        .align 2
names:  .word n1, n2, n3, n4, n5, n6

.text
.globl main

main:
  li   $s0, 111
  li   $s1, 222

  la   $a0, aqi
  li   $a1, 24
  la   $a2, cnt
  jal  day_report
  add  $s2, $v0, $zero

  la   $a0, cnt
  jal  print_counts

  li   $v0, 4
  la   $a0, mbad
  syscall

  li   $v0, 1
  add  $a0, $s2, $zero
  syscall

  li   $v0, 4
  la   $a0, hrs
  syscall

  la   $a0, aqi
  li   $a1, 24
  jal  max_hour
  add  $s3, $v0, $zero
  add  $s4, $v1, $zero

  li   $v0, 4
  la   $a0, m1
  syscall

  li   $v0, 1
  add  $a0, $s3, $zero
  syscall

  li   $v0, 4
  la   $a0, m2
  syscall

  li   $v0, 1
  add  $a0, $s4, $zero
  syscall

  li   $v0, 4
  la   $a0, hrs
  syscall

  li   $v0, 10
  syscall
# day_report
# $a0 = dia chi mang aqi
# $a1 = so gio
# $a2 = dia chi mang cnt
# Tra ve $v0 = so gio co muc AQI >= 3
day_report:
  # Cap phat khung stack 24 byte
  addi $sp, $sp, -24

  # Luu cac thanh ghi can bao toan
  sw   $ra, 20($sp)
  sw   $s0, 16($sp)
  sw   $s1, 12($sp)
  sw   $s2, 8($sp)
  sw   $s3, 4($sp)
  sw   $s4, 0($sp)

  # Sao chep tham so vao thanh ghi $s
  add  $s0, $a0, $zero    # dia chi mang aqi
  add  $s1, $a1, $zero    # so gio
  add  $s2, $a2, $zero    # dia chi mang cnt

  li   $s3, 0             # i = 0
  li   $s4, 0             # dem so gio muc >= 3

dr_loop:
  # Neu i >= n thi ket thuc
  slt  $t0, $s3, $s1
  beq  $t0, $zero, dr_done

  # Lay aqi[i]
  sll  $t0, $s3, 2
  add  $t0, $s0, $t0
  lw   $a0, 0($t0)

  # Goi aqi_level
  jal  aqi_level

  # Tinh dia chi cnt[muc - 1]
  addi $t0, $v0, -1
  sll  $t0, $t0, 2
  add  $t0, $s2, $t0

  # cnt[muc - 1] = cnt[muc - 1] + 1
  lw   $t1, 0($t0)
  addi $t1, $t1, 1
  sw   $t1, 0($t0)

  # Neu muc >= 3 thi tang bien dem
  slti $t2, $v0, 3
  bne  $t2, $zero, dr_next
  addi $s4, $s4, 1

dr_next:
  # i = i + 1
  addi $s3, $s3, 1
  j    dr_loop

dr_done:
  # Tra ve so gio co muc >= 3
  add  $v0, $s4, $zero

  # Khoi phuc cac thanh ghi
  lw   $s4, 0($sp)
  lw   $s3, 4($sp)
  lw   $s2, 8($sp)
  lw   $s1, 12($sp)
  lw   $s0, 16($sp)
  lw   $ra, 20($sp)

  # Giai phong stack
  addi $sp, $sp, 24
  jr   $ra


# =================================================
# aqi_level
# $a0 = gia tri AQI
# $v0 = muc AQI tu 1 den 6
# =================================================
aqi_level:
  slti $t0, $a0, 51       # AQI <= 50?
  bne  $t0, $zero, level1

  slti $t0, $a0, 101      # AQI <= 100?
  bne  $t0, $zero, level2

  slti $t0, $a0, 151      # AQI <= 150?
  bne  $t0, $zero, level3

  slti $t0, $a0, 201      # AQI <= 200?
  bne  $t0, $zero, level4

  slti $t0, $a0, 301      # AQI <= 300?
  bne  $t0, $zero, level5

  li   $v0, 6
  jr   $ra

level1:
  li   $v0, 1
  jr   $ra

level2:
  li   $v0, 2
  jr   $ra

level3:
  li   $v0, 3
  jr   $ra

level4:
  li   $v0, 4
  jr   $ra

level5:
  li   $v0, 5
  jr   $ra


# =================================================
# max_hour
# $a0 = dia chi mang
# $a1 = so phan tu
# $v0 = gia tri lon nhat
# $v1 = chi so cua gia tri lon nhat
# =================================================
max_hour:
  lw   $t0, 0($a0)        # max = aqi[0]
  li   $t1, 0             # vi tri max = 0
  li   $t2, 1             # i = 1

mh_loop:
  slt  $t3, $t2, $a1
  beq  $t3, $zero, mh_done

  # Lay aqi[i]
  sll  $t4, $t2, 2
  add  $t5, $a0, $t4
  lw   $t6, 0($t5)

  # Neu aqi[i] > max thi cap nhat
  slt  $t3, $t0, $t6
  beq  $t3, $zero, mh_next

  add  $t0, $t6, $zero
  add  $t1, $t2, $zero

mh_next:
  addi $t2, $t2, 1
  j    mh_loop

mh_done:
  add  $v0, $t0, $zero
  add  $v1, $t1, $zero
  jr   $ra


# =================================================
# print_counts (cho san)
# =================================================
print_counts:
  add  $t0, $a0, $zero
  la   $t1, names
  li   $t2, 6

pc_loop:
  beq  $t2, $zero, pc_done

  li   $v0, 4
  lw   $a0, 0($t1)
  syscall

  la   $a0, colon
  syscall

  li   $v0, 1
  lw   $a0, 0($t0)
  syscall

  li   $v0, 4
  la   $a0, hrs
  syscall

  addi $t0, $t0, 4
  addi $t1, $t1, 4
  addi $t2, $t2, -1
  j    pc_loop

pc_done:
  jr   $ra
