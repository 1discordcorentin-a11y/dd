-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_end__dust.lua
local H = ...
local abs = H.abs
local clamp = H.clamp
local cos = H.cos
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			r2 = (r1 + 0)
			r5 = (r1 + 0)
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[9][2], D[9][2], r6)
			r6 = (r4 * 0)
			r8 = (r4 * 0)
			r9 = mn(0.0, r4)
			r10 = fma(0.083333333333333329, r2, r6)
			r6 = fma(r5, 0.050000000000000003, r8)
			r5 = (D[8][1] * D[8][1])
			r8 = (r6 * 6.28318548)
			r2 = (D[10][1] * D[10][1])
			r11 = fma(D[8][2], D[8][2], r5)
			r5 = (r9 + (-0.0))
			r9 = clamp(r5, 0.0, 1.0)
			r5 = fma(D[8][3], D[8][3], r11)
			r11 = fma(D[10][2], D[10][2], r2)
			r2 = (r10 * 6.28318548)
			r12 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r5)
			r13 = floor(r10)
			r14 = fma(D[10][3], D[10][3], r11)
			r11 = floor(r6)
			r15 = sqrt(r12)
			r16 = cos(r2)
			r2 = (r7 > 0.0)
			r7 = sqrt(r14)
			r17 = (0.0 - r13)
			r13 = (r10 + r17)
			r10 = cos(r8)
			r8 = (0.0 - r11)
			r11 = (r6 + r8)
			r8 = A.ScaleAttr[1]
			r6 = (r15 > 0.0)
			r15 = fma(r13, (-0.20000000298023224), 1.0)
			r17 = r5
			r18 = r12
			r19 = r14
			if r2 then
				r20 = rsq(r5)
				r17 = r20
			end
			r20 = fma(r16, 0.5, 0.5)
			if r6 then
				r16 = rsq(r12)
				r18 = r16
			end
			r16 = (r7 > 0.0)
			r7 = fma(r10, 0.5, 0.5)
			r10 = (r13 >= 0.5)
			r13 = (r10 and 1.0 or 0.0)
			r10 = abs(r15)
			r15 = (r10 + (-0.0))
			r10 = (r11 >= 0.5)
			r12 = (r10 and 1.0 or 0.0)
			r10 = fma(r20, (-0.20000000298023224), 1.0)
			if r16 then
				r20 = rsq(r14)
				r19 = r20
			end
			r20 = fma(r7, 0, 1.0)
			r7 = fma(r13, (-0.20000000298023224), 0.20000000298023224)
			r13 = fma(r11, 0, 1.0)
			r11 = fma(r12, 0, 0)
			r12 = (r9 + r8)
			r8 = (r10 * 1)
			r10 = (1 * r20)
			r20 = (0.0 - r7)
			r7 = (r20 + 1.0)
			r20 = abs(r13)
			r13 = (r20 + (-0.0))
			r20 = (0.0 - r11)
			r11 = (r20 + 1.0)
			r20 = r10
			r9 = r13
			if r6 then
				r14 = (r18 * D[8][2])
				r5 = r14
			else
				r5 = 0.20000000298023224
			end
			r14 = fma(0, r15, r8)
			K[16] = r5
			if r6 then
				r5 = (r18 * D[9][2])
				r15 = r5
			else
				r15 = 0
			end
			r5 = abs(r7)
			r7 = (r5 + (-0.0))
			r5 = fma(0, r13, r10)
			r13 = abs(r11)
			r11 = (r13 + (-0.0))
			K[19] = r15
			if r2 then
				r15 = (r17 * D[8][1])
				r13 = r15
			else
				r13 = 0
			end
			K[20] = r13
			if r2 then
				r13 = (r17 * D[9][1])
				r20 = r13
			end
			K[14] = r20
			if r2 then
				r20 = (r17 * D[10][1])
				r9 = r20
			end
			r20 = fma(0, r7, r14)
			K[11] = r9
			if r6 then
				r9 = (r18 * D[10][2])
				r18 = r9
			else
				r18 = 0
			end
			r9 = fma(0, r11, r5)
			K[28] = r18
			if r16 then
				r18 = (r19 * D[8][3])
				r5 = r18
			else
				r5 = 1
			end
			K[18] = r5
			if r16 then
				r5 = (r19 * D[9][3])
				r18 = r5
			else
				r18 = 0
			end
			K[13] = r18
			if r16 then
				r18 = (r19 * D[10][3])
				r19 = r18
			else
				r19 = 0
			end
			K[17] = r19
			if (not r2) then
				K[11] = 0
			end
			if (not r2) then
				K[14] = 0
			end
			if (not r2) then
				K[20] = 0
			end
			if (not r6) then
				K[28] = 0
			end
			if (not r6) then
				K[19] = 0
			end
			if (not r6) then
				K[16] = 0
			end
			if (not r16) then
				K[17] = 0
			end
			if (not r16) then
				K[13] = 0
			end
			if (not r16) then
				K[18] = 0
			end
			r16 = (1.0 / r3)
			r3 = (r1 * r16)
			r16 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r2 = (r4 + r16)
			r19 = (r16 + r6)
			r18 = (r4 + r6)
			r5 = fma(r2, 0.5, (-0.5))
			r2 = fma(r19, 0.5, (-0.5))
			r19 = fma(r18, 0.5, (-0.5))
			r18 = (r3 + 0)
			r11 = (r4 * 2.0)
			r14 = floor(r11)
			r11 = (r16 * 2.0)
			r7 = floor(r11)
			r11 = (r6 * 2.0)
			r17 = fma(r18, 0.89999972432852193, 0.73000001907348633)
			r13 = floor(r11)
			r11 = (r14 < 0.0)
			r15 = (r11 and 1.0 or 0.0)
			r11 = fma(r18, 0, 1)
			r10 = (r14 > 0.0)
			r14 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.10000000149011612))
			r8 = fma(r18, 0.89999972432852193, 0.73000001907348633)
			r18 = (r7 < 0.0)
			r21 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r15)
			r15 = (r18 + r14)
			r14 = (r7 > 0.0)
			r7 = (r14 and 1.0 or 0.0)
			r14 = fma(0.526315942200275, r10, 0.81999999284744263)
			r18 = fma(0, r10, 1)
			r22 = fma(0.526315942200275, r10, 0.81999999284744263)
			r10 = (r3 + (-0.28999999165534973))
			r23 = (r3 + (-0.60000002384185791))
			r24 = (r13 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r13 > 0.0)
			r13 = (r24 and 1.0 or 0.0)
			r24 = fma(0.12903212161269001, r10, 0.92000001668930054)
			r26 = fma(0, r10, 1)
			r27 = fma(0.12903212161269001, r10, 0.92000001668930054)
			r10 = (r15 * 0)
			r15 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = fma(0.10000005960464833, r23, 0.95999997854232788)
			r31 = fma(0, r23, 1)
			r32 = fma(0.10000005960464833, r23, 0.95999997854232788)
			r23 = (0.0 - r25)
			r25 = (r23 + r13)
			r23 = (r3 >= 0)
			r13 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.10000000149011612)
			r33 = (r23 and 1.0 or 0.0)
			r23 = (0.0 - r21)
			r21 = (r23 + r7)
			r23 = fma(r13, (-0.73000001907348633), 0.73000001907348633)
			r7 = fma(r13, (-1), 1)
			r34 = fma(r13, (-0.73000001907348633), 0.73000001907348633)
			r35 = (r5 * 0)
			r5 = (r2 * 0)
			r2 = (r19 * 0)
			r19 = (0.0 - r33)
			r36 = fma(r13, r19, r13)
			r13 = (r21 * 0)
			r21 = (r3 >= 0.28999999165534973)
			r19 = (r21 and 1.0 or 0.0)
			r21 = fma(r35, 2.0, 0)
			r35 = fma(r5, 2.0, 0.087266460061073303)
			r5 = fma(r2, 2.0, 0)
			r2 = fma(r11, r36, r7)
			r7 = fma(r8, r36, r34)
			r34 = (0.0 - r19)
			r8 = fma(r33, r34, r33)
			r33 = A.ScaleAttr[4]
			r34 = (r3 >= 0.60000002384185791)
			r11 = (r34 and 1.0 or 0.0)
			r34 = fma(r17, r36, r23)
			r17 = (r25 * 0)
			r25 = fma(r18, r8, r2)
			r2 = (r5 * r10)
			r18 = (r10 * r29)
			r10 = fma(r22, r8, r7)
			r7 = A.ScaleAttr[3]
			r22 = (0.0 - r11)
			r23 = fma(r19, r22, r19)
			r22 = fma(r14, r8, r34)
			r34 = A.ScaleAttr[2]
			r14 = fma(r18, (-2.0), r29)
			r29 = (r21 * r13)
			r18 = fma(r26, r23, r25)
			r26 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r8 = A.LocalVecAttr[3]
			r19 = fma(r24, r23, r22)
			r24 = fma(r27, r23, r10)
			r27 = fma(r29, (-2.0), r21)
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r23 = (r1 + D[2][4])
			r22 = (r13 * r15)
			r13 = (r35 * r17)
			r36 = (r6 + (-0.5))
			r6 = (r17 * r28)
			r17 = (0.0 - r3)
			r37 = fma(r11, r17, r11)
			r17 = fma(r2, (-2.0), r5)
			r2 = fma(r22, (-2.0), r15)
			r22 = (r23 * r23)
			r15 = fma(r13, (-2.0), r35)
			r13 = fma(r36, 0, r14)
			r36 = fma(r30, r37, r19)
			r19 = fma(r31, r37, r18)
			r31 = fma(r32, r37, r24)
			r37 = (r22 * 0)
			r22 = fma(r6, (-2.0), r28)
			r6 = (r4 + (-0.5))
			r4 = (r16 + (-0.5))
			r16 = (r37 * 0.5)
			r28 = (r16 * (-1))
			r16 = (r37 * 0.5)
			r24 = (r16 * 0)
			r16 = (r37 * 0.5)
			r37 = (r16 * 0)
			r16 = fma(r6, 0, r2)
			r2 = fma(r4, 0, r22)
			r4 = fma(r23, r8, r24)
			r8 = fma(r17, r1, r13)
			r13 = fma(r23, r26, r37)
			r26 = fma(r3, 1, r19)
			r19 = fma(r27, r1, r16)
			r16 = fma(r15, r1, r2)
			r15 = fma(r23, r25, r28)
			r28 = fma(r3, 1, r36)
			r36 = fma(r3, 1, r31)
			r3 = fma(r4, r33, r10)
			r4 = fma(r13, r33, r29)
			r13 = (r26 * r34)
			r34 = cos(r8)
			r26 = fma(r15, r33, r21)
			r33 = sin(r19)
			r21 = cos(r19)
			r19 = (r12 * r28)
			r12 = sin(r8)
			r8 = (r36 * r7)
			r36 = sin(r16)
			r7 = (r4 * D[6][1])
			r28 = cos(r16)
			r16 = (r4 * D[4][1])
			r15 = (r4 * D[5][1])
			r4 = (r9 * r13)
			r9 = (r20 * r19)
			K[21] = (r8 * D[3][4])
			r8 = fma(r26, D[6][2], r7)
			r7 = fma(r26, D[4][2], r16)
			r16 = fma(r26, D[5][2], r15)
			K[25] = (r4 * D[3][3])
			K[24] = (r9 * D[3][2])
			r9 = (r33 * r36)
			K[29] = (r34 * r33)
			r4 = (r33 * r28)
			r33 = (r36 * r21)
			K[30] = (r34 * r21)
			r26 = (r21 * r28)
			K[8] = (r34 * r36)
			K[7] = (r34 * r28)
			r28 = (0.0 - r33)
			K[23] = fma(r12, r4, r28)
			r28 = (0.0 - r4)
			K[9] = fma(r12, r33, r28)
			K[10] = fma(r12, r26, r9)
			K[15] = fma(r12, r9, r26)
			K[12] = (0.0 - r12)
			r12 = fma(r3, D[6][3], r8)
			r8 = fma(r3, D[4][3], r7)
			r7 = fma(r3, D[5][3], r16)
			K[22] = (r8 + D[4][4])
			K[26] = (r7 + D[5][4])
			K[27] = (r12 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r6 = (K[21] * r7)
			r7 = (K[25] * r5)
			r5 = (K[24] * r8)
			r8 = (r7 * K[12])
			r9 = (r7 * K[30])
			r10 = fma(r5, K[7], r8)
			r8 = (r7 * K[29])
			r11 = fma(r5, K[10], r9)
			r9 = fma(K[8], r6, r10)
			r10 = (0.0 * r7)
			r7 = fma(r5, K[23], r8)
			r8 = fma(K[9], r6, r11)
			r11 = (0.0 + r9)
			r9 = fma(0.0, r5, r10)
			r10 = fma(K[15], r6, r7)
			r7 = (0.0 + r8)
			r8 = (r11 * K[20])
			r5 = (r11 * K[14])
			r12 = (0.0 + r10)
			r10 = fma(0.0, r6, r9)
			r9 = fma(r7, K[16], r8)
			r8 = (r11 * K[11])
			r11 = fma(r7, K[19], r5)
			r5 = (r10 + 1.0)
			r10 = fma(r12, K[18], r9)
			r9 = fma(r7, K[28], r8)
			r8 = fma(r12, K[13], r11)
			r11 = fma(K[22], r5, r10)
			r10 = fma(r12, K[17], r9)
			r12 = fma(K[26], r5, r8)
			r8 = (r11 * W[10][1])
			r9 = (r11 * W[8][1])
			r7 = (r11 * W[11][1])
			r6 = (r11 * W[9][1])
			r11 = fma(K[27], r5, r10)
			r10 = fma(r12, W[10][2], r8)
			r8 = fma(r12, W[8][2], r9)
			r9 = fma(r12, W[11][2], r7)
			r7 = fma(r12, W[9][2], r6)
			r12 = fma(r11, W[10][3], r10)
			r10 = fma(r11, W[8][3], r8)
			r8 = fma(r11, W[11][3], r9)
			r9 = fma(r11, W[9][3], r7)
			r11 = (r12 + W[10][4])
			r12 = (r10 + W[8][4])
			r10 = (r8 + W[11][4])
			r8 = (r9 + W[9][4])
			r2 = r12
			r3 = r8
			r1 = r11
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

