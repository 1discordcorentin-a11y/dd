-- oink.industries
-- lua source: lua/zarev/vp/za0370/ew0370_warp_main__firesmoke_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48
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
			r12 = r13
			if r10 then
				r10 = (r7 * D[8][2])
				r5 = r10
			end
			r10 = r5
			if (not r8) then
				r2 = 0
			end
			r7 = r2
			if r8 then
				r14 = (r2 * D[10][3])
				r15 = r14
			else
				r15 = 0
			end
			if r8 then
				r14 = (r2 * D[9][3])
				r16 = r14
			else
				r16 = 0
			end
			if r8 then
				r8 = (r2 * D[8][3])
				r7 = r8
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r14 = (r4 + r8)
			r17 = (r8 + r2)
			r18 = (r4 + r2)
			r19 = fma(r14, 0.5, (-0.5))
			r14 = fma(r17, 0.5, (-0.5))
			r17 = fma(r18, 0.5, (-0.5))
			r18 = (r4 * 2.0)
			r20 = floor(r18)
			r18 = (r20 < 0.0)
			r21 = (r18 and 1.0 or 0.0)
			r18 = (r20 > 0.0)
			r20 = (r18 and 1.0 or 0.0)
			r18 = (r3 + 0)
			r22 = (r8 * 2.0)
			r23 = floor(r22)
			r22 = (0.0 - r21)
			r21 = (r22 + r20)
			r20 = (r2 * 2.0)
			r22 = (r3 + (-0.14000000059604645))
			r24 = floor(r20)
			r20 = fma(r18, 7.4999999689559136, 0)
			r25 = fma(r18, 7.4999999689559136, 0)
			r26 = fma(r18, 7.4999999689559136, 0)
			r18 = (r3 + (-0.31000000238418579))
			r27 = fma(r22, 2.0000001753077772, 0.75999999046325684)
			r28 = fma(r22, 2.0000001753077772, 0.75999999046325684)
			r29 = fma(r22, 2.0000001753077772, 0.75999999046325684)
			r22 = (r3 + (-0.059999998658895493))
			r30 = fma(r18, 0.86956525494936665, 1.1000000238418579)
			r31 = (r19 * 0.01745329238474369)
			r19 = (r23 < 0.0)
			r32 = (r19 and 1.0 or 0.0)
			r19 = (r14 * 0)
			r14 = fma(3.8749999359715743, r22, 0.44999998807907104)
			r33 = fma(3.8749999359715743, r22, 0.44999998807907104)
			r34 = fma(3.8749999359715743, r22, 0.44999998807907104)
			r22 = fma(r18, 0.86956525494936665, 1.1000000238418579)
			r35 = (r24 < 0.0)
			r36 = (r35 and 1.0 or 0.0)
			r35 = (r23 > 0.0)
			r23 = (r35 and 1.0 or 0.0)
			r35 = (r17 * 0)
			r17 = (r24 > 0.0)
			r24 = (r17 and 1.0 or 0.0)
			r17 = fma(r18, 0.86956525494936665, 1.1000000238418579)
			r18 = fma(r31, 2.0, 0.034906584769487381)
			r31 = (0.0 - r32)
			r32 = (r31 + r23)
			r31 = (0.0 - r36)
			r36 = (r31 + r24)
			r24 = fma(r19, 2.0, 0)
			r19 = (r1 + D[2][4])
			r31 = fma(r35, 2.0, 0)
			r35 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r37 = A.LocalVecAttr[3]
			r38 = (r3 >= 0)
			r39 = (r38 and 1.0 or 0.0)
			r38 = (r3 >= 0.059999998658895493)
			r40 = (r38 and 1.0 or 0.0)
			r38 = (r1 * (-0.014499555797527194))
			r41 = fma(r39, 0, 0)
			r42 = fma(r39, 0, 0)
			r43 = fma(r39, 0, 0)
			r44 = (0.0 - r40)
			r45 = fma(r39, r44, r39)
			r39 = (r1 < 0.0010000000474974513)
			r44 = exp2(r38)
			r38 = fma(r20, r45, r41)
			r20 = fma(r25, r45, r42)
			r25 = fma(r26, r45, r43)
			r45 = (r19 * (-0.15200313166341733))
			r43 = exp2(r45)
			r45 = fma((-9.4912190572137671), r43, 9.4912190572137671)
			r43 = (0.0 - r45)
			r45 = (r19 + r43)
			r43 = (r45 * 9.9999976158147774)
			r45 = (r43 * 0)
			r43 = (r45 * 0)
			r26 = (r45 * 0.05000000074505806)
			r42 = (r45 * 0)
			r45 = (r19 * (-0.15200313166341733))
			r19 = exp2(r45)
			r45 = fma(r19, (-9.9999976158147774), 9.9999976158147774)
			r19 = fma(r45, r35, r43)
			r43 = fma(r45, r23, r26)
			r26 = fma(r45, r37, r42)
			r42 = (r1 * (-0.15200313166341733))
			r45 = exp2(r42)
			r42 = fma((-9.4912190572137671), r45, 9.4912190572137671)
			r45 = (0.0 - r42)
			r42 = (r1 + r45)
			r45 = (r42 * 9.9999976158147774)
			r42 = (r45 * 0)
			r45 = (r42 * 0)
			r41 = (r42 * 0.05000000074505806)
			r46 = (r42 * 0)
			r42 = (r1 * (-0.15200313166341733))
			r1 = exp2(r42)
			r42 = fma(r1, (-9.9999976158147774), 9.9999976158147774)
			r1 = fma(r42, r23, r41)
			r41 = fma(r42, r37, r46)
			r46 = r1
			r1 = r41
			r41 = fma(r42, r35, r45)
			r42 = r41
			if r39 then
				r39 = (r35 * r35)
				r41 = fma(r23, r23, r39)
				r39 = fma(r37, r37, r41)
				r41 = rsq(r39)
				r39 = (r41 * r35)
				r35 = (r41 * r23)
				r23 = (r41 * r37)
				r37 = fma(r39, (-0.0010000000474974513), r19)
				r39 = fma(r35, (-0.0010000000474974513), r43)
				r35 = fma(r23, (-0.0010000000474974513), r26)
				r42 = r37
				r46 = r39
				r1 = r35
			end
			r35 = (0.0 - r42)
			r42 = (r19 + r35)
			r35 = (r3 >= 0.14000000059604645)
			r39 = (r35 and 1.0 or 0.0)
			r35 = A.InitRotateAttr[1]
			r37 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r41 = fma(r44, (-100.00009536752259), 100.00009536752259)
			r44 = (r32 * 0)
			r32 = (0.0 - r46)
			r46 = (r43 + r32)
			r32 = (r3 >= 0.31000000238418579)
			r45 = (r32 and 1.0 or 0.0)
			r32 = (r42 * D[4][1])
			r47 = (0.0 - r39)
			r48 = fma(r40, r47, r40)
			r47 = (r36 * 0)
			r36 = (0.0 - r1)
			r1 = (r26 + r36)
			r36 = (r42 * D[5][1])
			r40 = (r42 * D[6][1])
			r42 = fma(r46, D[4][2], r32)
			r32 = (r21 * 0)
			r21 = fma(r14, r48, r38)
			r14 = (0.0 - r45)
			r38 = fma(r39, r14, r39)
			r39 = fma(r46, D[5][2], r36)
			r36 = fma(r34, r48, r25)
			r25 = fma(r1, D[4][3], r42)
			r42 = fma(r33, r48, r20)
			r33 = fma(r46, D[6][2], r40)
			r46 = fma(r27, r38, r21)
			r27 = fma(r1, D[5][3], r39)
			r39 = fma(r29, r38, r36)
			r29 = (0.0 + r25)
			r25 = fma(r28, r38, r42)
			r28 = fma(r1, D[6][3], r33)
			r1 = (r18 * r44)
			r33 = (0.0 + r27)
			r27 = (r47 * r37)
			r42 = (r29 * r29)
			r38 = (r44 * r35)
			r44 = (0.0 + r28)
			r28 = (r32 * r23)
			r36 = fma(r1, (-2.0), r18)
			r18 = A.ScaleAttr[2]
			r1 = fma(r27, (-2.0), r37)
			r37 = A.ScaleAttr[3]
			r27 = fma(r33, r33, r42)
			r42 = A.ScaleAttr[4]
			r21 = fma(r38, (-2.0), r35)
			r38 = (r3 >= 1)
			r3 = (r38 and 1.0 or 0.0)
			r38 = fma(r28, (-2.0), r23)
			r23 = A.LocalPosAttr[1]
			r28 = A.LocalPosAttr[2]
			r35 = A.LocalPosAttr[3]
			r40 = (r24 * r47)
			r47 = fma(r44, r44, r27)
			r27 = (r31 * r32)
			r32 = sqrt(r47)
			r47 = (0.0 - r3)
			r20 = fma(r45, r47, r45)
			r45 = (r8 + (-0.5))
			r8 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = fma(r40, (-2.0), r24)
			r24 = fma(r27, (-2.0), r31)
			r31 = fma(r22, r20, r46)
			r46 = fma(r30, r20, r25)
			r25 = fma(r45, 0, r1)
			r1 = fma(r8, 6.2831854820251465, r21)
			r21 = fma(r4, 0, r38)
			r4 = fma(r17, r20, r39)
			r17 = fma(r3, 1.7000000476837158, r31)
			r31 = (r32 < 0.0010000000474974513)
			r32 = fma(r3, 1.7000000476837158, r46)
			r46 = fma(r2, r41, r25)
			r2 = fma(r36, r41, r1)
			r1 = fma(r24, r41, r21)
			r41 = fma(r3, 1.7000000476837158, r4)
			r3 = r29
			r29 = r33
			r33 = r44
			if r31 then
				r31 = (r19 * D[6][1])
				r44 = (r19 * D[5][1])
				r4 = (r19 * D[4][1])
				r24 = fma(r43, D[6][2], r31)
				r31 = fma(r43, D[5][2], r44)
				r44 = fma(r43, D[4][2], r4)
				r4 = fma(r26, D[6][3], r24)
				r24 = fma(r26, D[5][3], r31)
				r31 = fma(r26, D[4][3], r44)
				r44 = (0.0 + r4)
				r4 = (0.0 + r24)
				r24 = (0.0 + r31)
				r3 = r24
				r29 = r4
				r33 = r44
			end
			r44 = (r3 * r3)
			r4 = fma(r19, r42, r23)
			r19 = fma(r43, r42, r28)
			r43 = (r11 * r29)
			r28 = (r13 * r33)
			r23 = (r9 * r17)
			r9 = fma(r29, r29, r44)
			r44 = fma(r26, r42, r35)
			r26 = (r32 * r18)
			r18 = (r28 == r43)
			r43 = fma(r33, r33, r9)
			r9 = (r4 * D[6][1])
			r28 = rsq(r43)
			r43 = (r4 * D[4][1])
			r32 = (r4 * D[5][1])
			K[9] = (r23 * D[3][2])
			r23 = (r41 * r37)
			r37 = fma(r19, D[6][2], r9)
			r9 = fma(r19, D[4][2], r43)
			r43 = fma(r19, D[5][2], r32)
			r19 = cos(r46)
			if r18 then
				r32 = fma(r15, 0.0010000000474974513, r11)
				r6 = r32
			end
			if r18 then
				r32 = fma(r7, 0.0010000000474974513, r5)
				r10 = r32
			end
			if r18 then
				r18 = fma(r16, 0.0010000000474974513, r13)
				r12 = r18
			end
			r18 = cos(r2)
			r16 = (r28 * r29)
			r29 = (r28 * r33)
			r33 = (r28 * r3)
			r28 = fma(r44, D[5][3], r43)
			K[18] = (r26 * D[3][3])
			K[19] = (r23 * D[3][4])
			r23 = (0.0 - r6)
			r26 = (r16 * r23)
			r23 = (0.0 - r10)
			r43 = (r29 * r23)
			r23 = (0.0 - r12)
			r3 = (r33 * r23)
			r23 = (0.0 - r12)
			r12 = (0.0 - r26)
			r26 = fma(r29, r23, r12)
			r12 = sin(r46)
			r46 = (0.0 - r6)
			r6 = (0.0 - r43)
			r43 = fma(r33, r46, r6)
			r6 = sin(r2)
			r2 = fma(r44, D[4][3], r9)
			r9 = cos(r1)
			r46 = (0.0 - r10)
			r10 = (0.0 - r3)
			r3 = fma(r16, r46, r10)
			r46 = sin(r1)
			r1 = fma(r44, D[6][3], r37)
			r44 = (r18 * r19)
			r37 = (r26 * r26)
			K[16] = (r28 + D[5][4])
			K[17] = (r2 + D[4][4])
			K[8] = (r1 + D[6][4])
			r1 = fma(r43, r43, r37)
			r37 = (r12 * r18)
			r2 = (r12 * r6)
			r28 = (0.0 - W[17][1])
			r10 = (K[17] + r28)
			r28 = (r6 * r19)
			r23 = (r9 * r19)
			r19 = fma(r3, r3, r1)
			r1 = (0.0 - W[17][2])
			r13 = (K[16] + r1)
			r1 = rsq(r19)
			r19 = fma(r46, r44, r2)
			r32 = (r10 * r10)
			r10 = (r18 * r9)
			r18 = (r12 * r9)
			r12 = (r9 * r6)
			r9 = fma(r46, r2, r44)
			r2 = (r19 * r33)
			r44 = fma(r13, r13, r32)
			r13 = (r19 * r16)
			r32 = (0.0 - W[17][3])
			r6 = (K[8] + r32)
			r32 = (0.0 - r37)
			r5 = fma(r46, r28, r32)
			r32 = (0.0 - r28)
			r28 = fma(r46, r37, r32)
			r37 = (r26 * r1)
			r26 = (r3 * r1)
			r3 = (r43 * r1)
			r43 = (r19 * r29)
			r19 = fma(r6, r6, r44)
			r44 = (r10 * r29)
			r6 = sqrt(r19)
			r19 = fma(r23, r37, r2)
			r2 = (r16 * r26)
			r1 = fma(r23, r3, r13)
			r13 = (r10 * r33)
			r32 = fma(r23, r26, r43)
			r23 = (r28 * r29)
			r43 = (r10 * r16)
			r10 = (0.0 - r2)
			r2 = fma(r29, r3, r10)
			r10 = (r28 * r33)
			r7 = (r29 * r37)
			r29 = (r28 * r16)
			r28 = (r33 * r3)
			r15 = (0.0 - r37)
			r11 = fma(r46, r15, r13)
			r13 = (0.0 - r3)
			r15 = fma(r46, r13, r43)
			r43 = fma(r18, r37, r10)
			r10 = (0.0 - r7)
			r7 = fma(r33, r26, r10)
			r33 = (0.0 - r26)
			r10 = fma(r46, r33, r44)
			r46 = (0.0 - r28)
			r28 = fma(r16, r37, r46)
			K[14] = fma(r12, r2, r11)
			r11 = fma(r18, r26, r23)
			r26 = fma(r18, r3, r29)
			K[13] = fma(r12, r7, r15)
			K[12] = fma(r5, r2, r19)
			K[11] = fma(r12, r28, r10)
			K[22] = fma(r9, r2, r43)
			K[10] = fma(r5, r7, r1)
			K[21] = fma(r5, r28, r32)
			K[7] = fma(r9, r7, r26)
			K[20] = fma(r9, r28, r11)
			r9 = mn(r6, 1)
			K[15] = (r9 * 1)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[9] * r8)
			r8 = (K[18] * r5)
			r5 = (K[19] * r7)
			r7 = (r8 * K[14])
			r9 = (r8 * K[13])
			r10 = fma(r6, K[12], r7)
			r7 = (r8 * K[11])
			r8 = fma(r6, K[10], r9)
			r9 = fma(r5, K[22], r10)
			r10 = fma(r6, K[21], r7)
			r7 = fma(r5, K[7], r8)
			r8 = (0.0 + r9)
			r9 = fma(r5, K[20], r10)
			r10 = (0.0 + r7)
			r7 = fma(K[15], r8, K[17])
			r8 = (0.0 + r9)
			r9 = fma(K[15], r10, K[16])
			r10 = (r7 * W[0][1])
			r5 = fma(K[15], r8, K[8])
			r8 = (r7 * W[1][1])
			r6 = (r7 * W[2][1])
			r11 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r8)
			r8 = fma(r9, W[2][2], r6)
			r6 = (r7 * W[3][1])
			r12 = fma(r5, W[0][3], r11)
			r11 = fma(r5, W[1][3], r10)
			r10 = fma(r5, W[2][3], r8)
			r8 = fma(r9, W[3][2], r6)
			r6 = (r12 + W[0][4])
			r12 = (r11 + W[1][4])
			r11 = (r10 + W[2][4])
			r10 = fma(r5, W[3][3], r8)
			r8 = (r6 * W[7][1])
			r13 = (r7 * W[11][1])
			r14 = (r11 + 0)
			r11 = (r10 + W[3][4])
			r10 = (r7 * W[9][1])
			r15 = fma(r12, W[7][2], r8)
			r8 = (r6 * W[6][1])
			r6 = (r7 * W[8][1])
			r7 = fma(r9, W[11][2], r13)
			r13 = fma(r9, W[9][2], r10)
			r10 = fma(r14, W[7][3], r15)
			r15 = fma(r12, W[6][2], r8)
			r12 = fma(r9, W[8][2], r6)
			r9 = fma(r5, W[11][3], r7)
			r7 = fma(r5, W[9][3], r13)
			r13 = fma(r11, W[7][4], r10)
			r10 = fma(r14, W[6][3], r15)
			r14 = (1.0 / r13)
			r13 = fma(r5, W[8][3], r12)
			r5 = (r9 + W[11][4])
			r4 = r5
			r9 = fma(r11, W[6][4], r10)
			r11 = (r7 + W[9][4])
			r7 = (r9 * r14)
			r2 = r11
			r11 = (r13 + W[8][4])
			r3 = r11
			r11 = (r7 * r5)
			r1 = r11
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

