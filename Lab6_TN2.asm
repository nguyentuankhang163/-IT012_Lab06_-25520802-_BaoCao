# Ma nguon 2 -- gio co chi so AQI cao nhat
.data
aqi:  .word  62,  58,  55,  52,  50,  57,  78, 112, 135, 128, 104,  92
      .word  85,  80,  83,  95, 118, 152, 168, 155, 131, 108,  88,  70
m1:   .asciiz "Cao nhat: "
m2:   .asciiz " luc "
m3:   .asciiz " gio\n"
.text
.globl main
main:
  la   $a0, aqi           # lan goi 1: ca ngay
  li   $a1, 24
  jal  max_hour
  add  $a0, $v0, $zero
  add  $a1, $v1, $zero
  jal  print_max
  # >>> lan goi 2: 8 gio dau ngay (gio 0 den gio 7)
  la   $a0, aqi
  li   $a1, 8
  jal  max_hour

  add  $a0, $v0, $zero
  add  $a1, $v1, $zero
  jal  print_max
  # >>> lan goi 3: 12 gio cuoi ngay, bat dau tu aqi[12]
  la   $a0, aqi
  addi $a0, $a0, 48    # ??a ch? aqi[12], vì 12 * 4 = 48
  li   $a1, 12
  jal  max_hour

  add  $a0, $v0, $zero
  addi $a1, $v1, 12    # ??i ch? s? t??ng ??i thành gi? trong ngày
  jal  print_max
  li   $v0, 10
  syscall

# max_hour: $a0 = dia chi mang, $a1 = so phan tu (>= 1)
#   tra ve $v0 = gia tri lon nhat, $v1 = chi so cua no
#   (neu co nhieu gia tri bang nhau, lay chi so nho nhat)
  # >>> Buoc 2.2
max_hour:
    lw   $v0, 0($a0)       # max = a[0]
    li   $v1, 0            # max_index = 0
    li   $t0, 1            # i = 1

loop_max:
    beq  $t0, $a1, done_max  # n?u i == n thì k?t thúc

    sll  $t1, $t0, 2       # offset = i * 4
    add  $t2, $a0, $t1     # ??a ch? a[i]
    lw   $t3, 0($t2)       # l?y a[i]

    slt  $t4, $v0, $t3     # n?u max < a[i], $t4 = 1
    beq  $t4, $zero, next_max

    add  $v0, $t3, $zero   # c?p nh?t max
    add  $v1, $t0, $zero   # c?p nh?t ch? s?

next_max:
    addi $t0, $t0, 1       # i++
    j loop_max

done_max:
    jr $ra

# print_max (cho san): $a0 = chi so AQI, $a1 = gio
print_max:
  add  $t0, $a0, $zero
  li   $v0, 4
  la   $a0, m1
  syscall
  li   $v0, 1
  add  $a0, $t0, $zero
  syscall
  li   $v0, 4
  la   $a0, m2
  syscall
  li   $v0, 1
  add  $a0, $a1, $zero
  syscall
  li   $v0, 4
  la   $a0, m3
  syscall
  jr   $ra
