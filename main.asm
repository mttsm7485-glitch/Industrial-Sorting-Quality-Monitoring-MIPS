.data
temp_min:   .word 20
temp_max:   .word 40
volume_min: .word 40
volume_max: .word 60
weight_min: .word 90
weight_max: .word 110
end:       .asciiz "The Program Has Ended...\n"
warning:   .asciiz "Please Enter An Available Option\n"
options:     .asciiz "\nTo Add New Product Enter 1\nTo Show Statistics Enter 2\nTo Show All Products Enter 3\nTo Exit Enter 4\n"
choice:    .asciiz "Enter Your Choice : "
the_temp:  .asciiz "Enter The temp  : "
the_volume:.asciiz "Enter The volume: "
the_weight:.asciiz "Enter The weight: "
full:      .asciiz "The list Full.\n"
msg_all:   .asciiz "\nAll Products: "
msg_pos:   .asciiz "\nPositive Products: "
msg_neg:   .asciiz "\nNegative Products: "
msg_remaining: .asciiz "\nRemaining Capacity: "
not_ready: .asciiz "\nThis option is not implemented yet.\n"
msg_product: .asciiz "\nProduct Number: "
msg_temp:    .asciiz "\nTemperature: "
msg_volume:  .asciiz "\nVolume: "
msg_weight:  .asciiz "\nWeight: "
msg_quality: .asciiz "\nQuality: "
msg_positive: .asciiz "Positive"
msg_negative: .asciiz "Negative"
msg_temp_fail: .asciiz "\nTemperature Failures: "
msg_volume_fail: .asciiz "\nVolume Failures: "
msg_weight_fail: .asciiz "\nWeight Failures: "
quality        : .asciiz "\n The Quality :"


.align 2
all_count: .word 0
pos_count: .word 0
neg_count: .word 0

all_product: .space 3200
pos_product: .space 3200
neg_product: .space 3200
.text
.globl main

main:
li $v0,4
la $a0,options
syscall

li $v0,4
la $a0,choice
syscall


again:
li $v0,5
syscall
move $s0,$v0


li $t2,1
slt $t0,$s0,$t2
bne $t0,$zero,invalid


li $t3,5
slt $t0,$s0,$t3
beq $t0,$zero,invalid


li $t1,1
beq $s0,$t1,option1

li $t1,2
beq $s0,$t1,option2

li $t1,3
beq $s0,$t1,option3



li $t1,4
beq $s0,$t1,option4


invalid:
li $v0,4
la $a0,warning
syscall
j main
#=================================================

option4:
li $v0,4
la $a0,end
syscall

li $v0,10
syscall

#===================================================================
option1:

lw $t1,all_count
li $t3,100
slt $t2,$t1,$t3
beq $t2,$zero,array_full

li $v0,4
la $a0,the_temp
syscall

li $v0,5
syscall
move $s1,$v0


li $v0,4
la $a0,the_volume
syscall

li $v0,5
syscall
move $s2,$v0

li $v0,4
la $a0,the_weight
syscall

li $v0,5
syscall
move $s3,$v0

jal check_product

jal store_product

j main


check_product:

addi $sp,$sp,-4
sw $ra,0($sp)


lw $a0,temp_min
lw $a1,temp_max
move $a2,$s1
jal check_range
move $s4,$v0


lw $a0,volume_min
lw $a1,volume_max
move $a2,$s2
jal check_range
move $s5,$v0


lw $a0,weight_min
lw $a1,weight_max
move $a2,$s3
jal check_range
move $s6,$v0


and $t1,$s4,$s5
and $v0,$t1,$s6


lw $ra,0($sp)
addi $sp,$sp,4
jr $ra


check_range:

slt $v0,$a2,$a0
bne $v0,$zero,range_false

slt $v0,$a1,$a2
bne $v0,$zero,range_false

li $v0,1
jr $ra


range_false:
li $v0,0
jr $ra


store_product:

la $t0,all_product
lw $t1,all_count

sll $t2,$t1,5
add $t0,$t0,$t2

addi $t1,$t1,1

sw $t1,0($t0)
sw $s1,4($t0)
sw $s2,8($t0)
sw $s3,12($t0)
sw $s4,16($t0)
sw $s5,20($t0)
sw $s6,24($t0)
sw $v0,28($t0)

sw $t1,all_count

beq $v0,$zero,add_negative
j add_positive


array_full:

li $v0,4
la $a0,full
syscall

j main

add_negative:

la $t0,neg_product
lw $t1,neg_count

sll $t2,$t1,5
add $t0,$t0,$t2

addi $t1,$t1,1

lw $t3,all_count

sw $t3,0($t0)
sw $s1,4($t0)
sw $s2,8($t0)
sw $s3,12($t0)
sw $s4,16($t0)
sw $s5,20($t0)
sw $s6,24($t0)
sw $v0,28($t0)

sw $t1,neg_count

j done3

add_positive:

la $t0,pos_product
lw $t1,pos_count

sll $t2,$t1,5
add $t0,$t0,$t2

addi $t1,$t1,1

lw $t3,all_count

sw $t3,0($t0)
sw $s1,4($t0)
sw $s2,8($t0)
sw $s3,12($t0)
sw $s4,16($t0)
sw $s5,20($t0)
sw $s6,24($t0)
sw $v0,28($t0)

sw $t1,pos_count

j done3


done3:
jr $ra

#================================================================
option2:

li $v0,4
la $a0,msg_all
syscall

lw $a0,all_count
li $v0,1
syscall



li $v0,4
la $a0,msg_pos
syscall

li $v0,1
lw $a0,pos_count
syscall


li $v0,4
la $a0,msg_neg
syscall

lw $a0,neg_count
li $v0,1
syscall

li $v0,11
li $a0,10
syscall




li $v0,4
la $a0,msg_remaining
syscall

li $t0,100
lw $a0 ,all_count
sub $a0,$t0,$a0
li $v0,1
syscall 

li $v0,11
li $a0,10
syscall
jal calculate_quality    
jal failure_analysis

j main
failure_analysis:

la $t0,neg_product
lw $t1,neg_count
sll $t1,$t1,5
li $t2,0

# Failure Counters
li $t7,0
li $t8,0
li $t9,0

loop:
beq $t2,$t1,end_analysis

add $t3,$t0,$t2

lw $t4,16($t3)
lw $t5,20($t3)
lw $t6,24($t3)

bne $t4,$zero,check_volume
addi $t7,$t7,1

check_volume:
bne $t5,$zero,check_weight
addi $t8,$t8,1

check_weight:
bne $t6,$zero,next_analysis_product
addi $t9,$t9,1

next_analysis_product:
addi $t2,$t2,32
j loop


end_analysis:
li $v0,4
la $a0,msg_temp_fail
syscall

li $v0,1
move $a0,$t7
syscall


li $v0,4
la $a0,msg_volume_fail
syscall

li $v0,1
move $a0,$t8
syscall

li $v0,4
la $a0,msg_weight_fail
syscall
li $v0,1
move $a0,$t9
syscall

jr $ra



option3:

la $t0,all_product
lw $t1,all_count

li $t2,0

show_loop:

beq $t2,$t1,show_done

# Product Number
li $v0,4
la $a0,msg_product
syscall

lw $a0,0($t0)
li $v0,1
syscall

# Temperature
li $v0,4
la $a0,msg_temp
syscall

lw $a0,4($t0)
li $v0,1
syscall

# Volume
li $v0,4
la $a0,msg_volume
syscall

lw $a0,8($t0)
li $v0,1
syscall

# Weight
li $v0,4
la $a0,msg_weight
syscall

lw $a0,12($t0)
li $v0,1
syscall

# Quality
li $v0,4
la $a0,msg_quality
syscall

lw $t3,28($t0)

beq $t3,$zero,show_negative

li $v0,4
la $a0,msg_positive
syscall

j next_product

show_negative:

li $v0,4
la $a0,msg_negative
syscall

next_product:

li $v0,11
li $a0,10
syscall

addi $t0,$t0,32
addi $t2,$t2,1

j show_loop

show_done:

j main


calculate_quality:

lw $a0,pos_count
lw $a1,all_count

bne $a1,$zero,Quality

li $v0,4
la $a0,msg_quality
syscall

li $v1,0

li $v0,1
move $a0,$v1
syscall

li $v0,11
li $a0,37
syscall

jr $ra

Quality:

li $t2,100
mul $v0,$a0,$t2

div $v0,$a1
mflo $v1

li $v0,4
la $a0,msg_quality
syscall

li $v0,1
move $a0,$v1
syscall

li $v0,11
li $a0,37
syscall

jr $ra

#End Program

