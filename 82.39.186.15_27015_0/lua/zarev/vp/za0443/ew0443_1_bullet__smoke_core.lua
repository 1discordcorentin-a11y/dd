-- oink.industries
-- lua source: lua/zarev/vp/za0443/ew0443_1_bullet__smoke_core.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (D[9][1] * D[9][1])
			r5 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = fma(D[10][3], D[10][3], r2)
			r2 = A.ScaleAttr[1]
			r7 = mn(0.0, r4)
			r8 = sqrt(r5)
			r9 = (r7 + (-0.0))
			r7 = clamp(r9, 0.0, 1.0)
			r9 = sqrt(r6)
			r10 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			if r10 then
				r9 = rsq(r5)
				r5 = r9
			else
				r5 = 0
			end
			r9 = (r7 + r2)
			r7 = r5
			if (not r10) then
				r7 = 0
			end
			r5 = r7
			if r8 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if r10 then
				r6 = (r7 * D[10][2])
				r11 = r6
			else
				r11 = 0
			end
			r6 = r11
			if r10 then
				r12 = (r7 * D[9][2])
				r13 = r12
			else
				r13 = 0
			end
			if r10 then
				r10 = (r7 * D[8][2])
				r5 = r10
			end
			if (not r8) then
				r2 = 0
			end
			r10 = r2
			if r8 then
				r7 = (r2 * D[10][3])
				r12 = r7
			else
				r12 = 0
			end
			if r8 then
				r7 = (r2 * D[9][3])
				r14 = r7
			else
				r14 = 0
			end
			if r8 then
				r8 = (r2 * D[8][3])
				r10 = r8
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[3]
			r2 = A.RandomAttr[2]
			r7 = (r4 + r8)
			r15 = (r4 + r2)
			r16 = (r2 + r8)
			r17 = fma(r7, 0.5, (-0.5))
			r7 = fma(r15, 0.5, (-0.5))
			r15 = fma(r16, 0.5, (-0.5))
			r16 = (r4 * 2.0)
			r18 = floor(r16)
			r16 = (r8 * 2.0)
			r19 = floor(r16)
			r16 = (r2 * 2.0)
			r20 = floor(r16)
			r16 = (r3 >= 0)
			r21 = (r16 and 1.0 or 0.0)
			r16 = (r3 + 0)
			r22 = (r3 + (-0.059999998658895493))
			r23 = (r18 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r18 > 0.0)
			r18 = (r23 and 1.0 or 0.0)
			r23 = fma(r16, 7.4999999689559136, 0)
			r25 = fma(r16, 7.4999999689559136, 0)
			r26 = fma(r16, 7.4999999689559136, 0)
			r16 = fma(3.8749999359715743, r22, 0.44999998807907104)
			r27 = fma(3.8749999359715743, r22, 0.44999998807907104)
			r28 = fma(3.8749999359715743, r22, 0.44999998807907104)
			r22 = (r3 + (-0.14000000059604645))
			r29 = (r3 + (-0.31000000238418579))
			r30 = (0.0 - r24)
			r24 = (r30 + r18)
			r30 = fma(2.0000001753077772, r22, 0.75999999046325684)
			r18 = fma(r29, 0.86956525494936665, 1.1000000238418579)
			r31 = fma(2.0000001753077772, r22, 0.75999999046325684)
			r32 = fma(2.0000001753077772, r22, 0.75999999046325684)
			r22 = fma(r29, 0.86956525494936665, 1.1000000238418579)
			r33 = fma(r29, 0.86956525494936665, 1.1000000238418579)
			r29 = (r19 < 0.0)
			r34 = (r29 and 1.0 or 0.0)
			r29 = (r20 < 0.0)
			r35 = (r29 and 1.0 or 0.0)
			r29 = (r1 + D[2][4])
			r36 = (r19 > 0.0)
			r19 = (r36 and 1.0 or 0.0)
			r36 = (r20 > 0.0)
			r20 = (r36 and 1.0 or 0.0)
			r36 = (r1 * (-0.029146317580716615))
			r37 = (0.0 - r34)
			r34 = (r37 + r19)
			r37 = fma(r21, 0, 0)
			r19 = (r3 >= 0.059999998658895493)
			r38 = (r19 and 1.0 or 0.0)
			r19 = (r7 * 0.02617993950843811)
			r7 = (0.0 - r35)
			r35 = (r7 + r20)
			r7 = (r15 * 0)
			r15 = (r17 * 0)
			r17 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r39 = A.LocalVecAttr[3]
			r40 = fma(r21, 0, 0)
			r41 = fma(r21, 0, 0)
			r42 = exp2(r36)
			r36 = (0.0 - r38)
			r43 = fma(r21, r36, r21)
			r36 = (r1 < 0.0010000000474974513)
			r21 = fma(r23, r43, r37)
			r37 = fma(r19, 2.0, 0.069813169538974762)
			r19 = fma(r7, 2.0, 0)
			r7 = fma(r15, 2.0, 0)
			r15 = fma(r26, r43, r41)
			r26 = fma(r42, (-50.000047683761295), 50.000047683761295)
			r42 = fma(r25, r43, r40)
			r40 = (r29 * (-0.13606150799780575))
			r43 = exp2(r40)
			r40 = fma((-10.603256139298898), r43, 10.603256139298898)
			r43 = (0.0 - r40)
			r40 = (r29 + r43)
			r43 = (r40 * 11.111114348895228)
			r40 = (r43 * 0)
			r43 = (r40 * 0)
			r25 = (r40 * 0.05000000074505806)
			r41 = (r40 * 0)
			r40 = (r29 * (-0.13606150799780575))
			r29 = exp2(r40)
			r40 = fma(r29, (-11.111114348895228), 11.111114348895228)
			r29 = fma(r40, r17, r43)
			r43 = fma(r40, r20, r25)
			r25 = fma(r40, r39, r41)
			r41 = (r1 * (-0.13606150799780575))
			r40 = exp2(r41)
			r41 = fma((-10.603256139298898), r40, 10.603256139298898)
			r40 = (0.0 - r41)
			r41 = (r1 + r40)
			r40 = (r41 * 11.111114348895228)
			r41 = (r40 * 0)
			r40 = (r41 * 0)
			r23 = (r41 * 0.05000000074505806)
			r44 = (r41 * 0)
			r41 = (r1 * (-0.13606150799780575))
			r1 = exp2(r41)
			r41 = fma(r1, (-11.111114348895228), 11.111114348895228)
			r1 = fma(r41, r20, r23)
			r23 = fma(r41, r39, r44)
			r44 = fma(r41, r17, r40)
			r41 = r44
			r44 = r1
			r1 = r23
			if r36 then
				r36 = (r17 * r17)
				r23 = fma(r20, r20, r36)
				r36 = fma(r39, r39, r23)
				r23 = rsq(r36)
				r36 = (r23 * r17)
				r17 = (r23 * r20)
				r20 = (r23 * r39)
				r39 = fma(r36, (-0.0010000000474974513), r29)
				r36 = fma(r17, (-0.0010000000474974513), r43)
				r17 = fma(r20, (-0.0010000000474974513), r25)
				r41 = r39
				r44 = r36
				r1 = r17
			end
			r17 = (0.0 - r41)
			r41 = (r29 + r17)
			r17 = A.InitRotateAttr[1]
			r36 = A.InitRotateAttr[2]
			r39 = A.InitRotateAttr[3]
			r20 = (r3 >= 0.14000000059604645)
			r23 = (r20 and 1.0 or 0.0)
			r20 = (r35 * 0)
			r35 = (0.0 - r44)
			r44 = (r43 + r35)
			r35 = (r24 * 0)
			r24 = (r3 >= 0.31000000238418579)
			r40 = (r24 and 1.0 or 0.0)
			r24 = (r41 * D[4][1])
			r45 = (0.0 - r23)
			r46 = fma(r38, r45, r38)
			r38 = (0.0 - r1)
			r1 = (r25 + r38)
			r38 = (r41 * D[5][1])
			r45 = (r34 * 0)
			r34 = (0.0 - r40)
			r47 = fma(r23, r34, r23)
			r23 = fma(r44, D[4][2], r24)
			r24 = fma(r27, r46, r42)
			r27 = (r41 * D[6][1])
			r41 = fma(r44, D[5][2], r38)
			r38 = fma(r16, r46, r21)
			r21 = fma(r28, r46, r15)
			r46 = fma(r1, D[4][3], r23)
			r23 = fma(r30, r47, r24)
			r30 = fma(r44, D[6][2], r27)
			r44 = fma(r1, D[5][3], r41)
			r41 = (r37 * r20)
			r27 = fma(r32, r47, r21)
			r21 = (0.0 + r46)
			r46 = (r20 * r17)
			r20 = fma(r1, D[6][3], r30)
			r1 = (0.0 + r44)
			r44 = fma(r31, r47, r38)
			r31 = A.ScaleAttr[4]
			r38 = fma(r41, (-2.0), r37)
			r37 = (r21 * r21)
			r41 = fma(r46, (-2.0), r17)
			r17 = (r45 * r36)
			r46 = (0.0 + r20)
			r20 = (r35 * r39)
			r47 = (r3 >= 1)
			r3 = (r47 and 1.0 or 0.0)
			r47 = fma(r1, r1, r37)
			r37 = A.LocalPosAttr[1]
			r30 = A.LocalPosAttr[2]
			r32 = A.LocalPosAttr[3]
			r24 = (r7 * r35)
			r35 = fma(r17, (-2.0), r36)
			r36 = (r19 * r45)
			r45 = fma(r20, (-2.0), r39)
			r39 = A.ScaleAttr[2]
			r20 = (0.0 - r3)
			r17 = fma(r40, r20, r40)
			r40 = fma(r46, r46, r47)
			r47 = A.ScaleAttr[3]
			r20 = (r2 + (-0.5))
			r2 = sqrt(r40)
			r40 = (r4 + (-0.5))
			r4 = (r8 + (-0.5))
			r8 = fma(r24, (-2.0), r7)
			r7 = fma(r33, r17, r44)
			r33 = fma(r36, (-2.0), r19)
			r19 = fma(r18, r17, r23)
			r18 = fma(r20, 0, r35)
			r35 = fma(r40, 6.2831854820251465, r41)
			r40 = fma(r4, 0, r45)
			r4 = fma(r22, r17, r27)
			r22 = fma(r3, 1.7000000476837158, r7)
			r7 = fma(r3, 1.7000000476837158, r19)
			r19 = fma(r33, r26, r18)
			r33 = (r2 < 0.0010000000474974513)
			r2 = fma(r38, r26, r35)
			r35 = fma(r8, r26, r40)
			r26 = fma(r3, 1.7000000476837158, r4)
			r4 = fma(r29, r31, r37)
			r37 = r21
			r21 = r1
			r1 = r46
			if r33 then
				r33 = (r29 * D[6][1])
				r46 = (r29 * D[5][1])
				r3 = (r29 * D[4][1])
				r29 = fma(r43, D[6][2], r33)
				r33 = fma(r43, D[5][2], r46)
				r46 = fma(r43, D[4][2], r3)
				r3 = fma(r25, D[6][3], r29)
				r29 = fma(r25, D[5][3], r33)
				r33 = fma(r25, D[4][3], r46)
				r46 = (0.0 + r3)
				r3 = (0.0 + r29)
				r29 = (0.0 + r33)
				r37 = r29
				r21 = r3
				r1 = r46
			end
			r46 = (r37 * r37)
			r3 = (r21 * r11)
			r29 = (r1 * r13)
			r33 = (r9 * r22)
			r22 = fma(r43, r31, r30)
			r43 = (r4 * D[4][1])
			r30 = fma(r21, r21, r46)
			r46 = fma(r25, r31, r32)
			r31 = (r7 * r39)
			r7 = (r29 == r3)
			K[18] = (r33 * D[3][2])
			r33 = fma(r1, r1, r30)
			r30 = rsq(r33)
			r33 = fma(r22, D[4][2], r43)
			K[22] = (r31 * D[3][3])
			r31 = (r4 * D[5][1])
			r43 = (r4 * D[6][1])
			r4 = (r26 * r47)
			r47 = fma(r46, D[4][3], r33)
			r33 = r5
			r26 = r13
			if r7 then
				r29 = fma(r12, 0.0010000000474974513, r11)
				r6 = r29
			end
			if r7 then
				r29 = fma(r10, 0.0010000000474974513, r5)
				r33 = r29
			end
			if r7 then
				r7 = fma(r14, 0.0010000000474974513, r13)
				r26 = r7
			end
			r7 = fma(r22, D[5][2], r31)
			r31 = (r30 * r21)
			r21 = cos(r35)
			r13 = (r30 * r1)
			r1 = (r30 * r37)
			K[16] = (r47 + D[4][4])
			r47 = fma(r22, D[6][2], r43)
			r43 = (0.0 - r6)
			r22 = (r31 * r43)
			r43 = (0.0 - r33)
			r37 = (r13 * r43)
			r43 = (0.0 - W[17][1])
			r30 = (K[16] + r43)
			r43 = sin(r2)
			r14 = (0.0 - r26)
			r29 = (0.0 - r22)
			r22 = fma(r13, r14, r29)
			r14 = cos(r19)
			r29 = (0.0 - r6)
			r6 = (0.0 - r37)
			r37 = fma(r1, r29, r6)
			r6 = sin(r19)
			r19 = (0.0 - r26)
			r26 = (r1 * r19)
			r19 = fma(r46, D[5][3], r7)
			r7 = cos(r2)
			K[10] = (r4 * D[3][4])
			r4 = (r30 * r30)
			r30 = (r22 * r22)
			r2 = (0.0 - r33)
			r33 = (0.0 - r26)
			r26 = fma(r31, r2, r33)
			K[14] = (r19 + D[5][4])
			r19 = sin(r35)
			r35 = fma(r46, D[6][3], r47)
			r46 = fma(r37, r37, r30)
			r30 = (r14 * r43)
			r47 = (r43 * r6)
			r33 = (0.0 - W[17][2])
			r2 = (K[14] + r33)
			r33 = (r14 * r7)
			K[19] = (r35 + D[6][4])
			r35 = fma(r26, r26, r46)
			r46 = (r14 * r21)
			r14 = rsq(r35)
			r35 = (r43 * r21)
			r43 = (r6 * r7)
			r29 = (r7 * r21)
			r7 = fma(r2, r2, r4)
			r2 = (0.0 - W[17][3])
			r4 = (K[19] + r2)
			r2 = fma(r19, r33, r47)
			r10 = (r6 * r21)
			r6 = fma(r19, r47, r33)
			r47 = (0.0 - r43)
			r33 = fma(r19, r30, r47)
			r47 = (0.0 - r30)
			r30 = fma(r19, r43, r47)
			r43 = fma(r4, r4, r7)
			r4 = (r2 * r31)
			r7 = sqrt(r43)
			r43 = (r37 * r14)
			r37 = (r26 * r14)
			r26 = (r22 * r14)
			r14 = (r29 * r31)
			r22 = (r2 * r1)
			r47 = (r29 * r1)
			r21 = (r29 * r13)
			r29 = (r2 * r13)
			r2 = fma(r46, r43, r4)
			r4 = (r31 * r37)
			r5 = (0.0 - r43)
			r12 = fma(r19, r5, r14)
			r5 = fma(r46, r26, r22)
			r22 = (r30 * r31)
			r14 = (r30 * r13)
			r11 = fma(r46, r37, r29)
			r46 = (r13 * r26)
			r29 = (0.0 - r26)
			r3 = fma(r19, r29, r47)
			r47 = (0.0 - r4)
			r4 = fma(r13, r43, r47)
			r13 = (0.0 - r37)
			r47 = fma(r19, r13, r21)
			r19 = (r30 * r1)
			r30 = fma(r10, r43, r22)
			r22 = fma(r10, r37, r14)
			r14 = (r1 * r43)
			r43 = (0.0 - r46)
			r46 = fma(r1, r37, r43)
			K[20] = fma(r35, r4, r3)
			r3 = fma(r10, r26, r19)
			K[15] = fma(r33, r4, r5)
			r5 = (0.0 - r14)
			r14 = fma(r31, r26, r5)
			K[13] = fma(r35, r46, r12)
			K[7] = fma(r6, r4, r3)
			K[12] = fma(r33, r46, r2)
			K[17] = fma(r6, r46, r30)
			K[11] = fma(r35, r14, r47)
			K[9] = fma(r33, r14, r11)
			r33 = mn(r7, 1)
			K[8] = fma(r6, r14, r22)
			K[21] = (r33 * 1)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r4 = 1
			r2 = 0
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[18] * r8)
			r8 = (K[22] * r5)
			r5 = (K[10] * r7)
			r7 = (r8 * K[20])
			r9 = (r8 * K[13])
			r10 = fma(r6, K[15], r7)
			r7 = (r8 * K[11])
			r8 = fma(r6, K[12], r9)
			r9 = fma(r5, K[7], r10)
			r10 = fma(r6, K[9], r7)
			r7 = fma(r5, K[17], r8)
			r8 = (0.0 + r9)
			r9 = fma(r5, K[8], r10)
			r5 = (0.0 + r7)
			r7 = fma(K[21], r8, K[16])
			r8 = (0.0 + r9)
			r9 = fma(K[21], r5, K[14])
			r5 = (r7 * W[11][1])
			r10 = (r7 * W[10][1])
			r6 = (r7 * W[9][1])
			r11 = (r7 * W[8][1])
			r7 = fma(K[21], r8, K[19])
			r8 = fma(r9, W[11][2], r5)
			r5 = fma(r9, W[10][2], r10)
			r10 = fma(r9, W[9][2], r6)
			r6 = fma(r9, W[8][2], r11)
			r9 = fma(r7, W[11][3], r8)
			r8 = fma(r7, W[10][3], r5)
			r5 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[8][3], r6)
			r7 = (r9 + W[11][4])
			r9 = (r8 + W[10][4])
			r8 = (r5 + W[9][4])
			r5 = (r10 + W[8][4])
			r2 = r5
			r3 = r8
			r1 = r9
			r4 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

