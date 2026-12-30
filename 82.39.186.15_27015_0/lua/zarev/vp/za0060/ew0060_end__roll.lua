-- oink.industries
-- lua source: lua/zarev/vp/za0060/ew0060_end__roll.lua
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
			r9 = fma(D[9][3], D[9][3], r7)
			r7 = fma(0.10000000000000001, r2, r6)
			r6 = (D[8][1] * D[8][1])
			r2 = fma(r5, 0.050000000000000003, r8)
			r5 = fma(D[8][2], D[8][2], r6)
			r6 = (D[10][1] * D[10][1])
			r8 = (r7 * 6.28318548)
			r10 = (r2 * 6.28318548)
			r11 = fma(D[10][2], D[10][2], r6)
			r6 = floor(r7)
			r12 = fma(D[8][3], D[8][3], r5)
			r5 = floor(r2)
			r13 = sqrt(r12)
			r14 = cos(r8)
			r8 = fma(D[10][3], D[10][3], r11)
			r11 = cos(r10)
			r10 = sqrt(r8)
			r15 = sqrt(r9)
			r16 = (0.0 - r6)
			r6 = (r7 + r16)
			r7 = (0.0 - r5)
			r5 = (r2 + r7)
			r2 = A.ScaleAttr[1]
			r7 = (r13 > 0.0)
			r13 = fma(r14, 0.5, 0.5)
			r14 = fma(r11, 0.5, 0.5)
			r11 = (r15 > 0.0)
			r15 = (r6 >= 0.5)
			r16 = (r15 and 1.0 or 0.0)
			r15 = r12
			r17 = r9
			r18 = r8
			r19 = r2
			if r7 then
				r20 = rsq(r12)
				r15 = r20
			end
			r20 = (r10 > 0.0)
			if r11 then
				r10 = rsq(r9)
				r17 = r10
			end
			r10 = (r5 >= 0.5)
			r9 = (r10 and 1.0 or 0.0)
			r10 = fma(r6, (-0.25), 1.0)
			r6 = fma(r13, (-0.25), 1.0)
			r13 = fma(r14, 0, 1.0)
			r14 = fma(r16, (-0.25), 0.25)
			if r20 then
				r16 = rsq(r8)
				r18 = r16
			end
			r16 = fma(r5, 0, 1.0)
			r5 = fma(r9, 0, 0)
			r9 = (r6 * 1)
			r6 = (1 * r13)
			r13 = abs(r10)
			r10 = (r13 + (-0.0))
			r13 = (0.0 - r14)
			r14 = (r13 + 1.0)
			r13 = abs(r16)
			r8 = (r13 + (-0.0))
			r13 = mn(0.0, r4)
			r12 = (0.0 - r5)
			r5 = (r12 + 1.0)
			r12 = r16
			r16 = r8
			r21 = r6
			if r7 then
				r22 = (r15 * D[9][1])
				r12 = r22
			end
			r22 = fma(0, r10, r9)
			r10 = abs(r14)
			r14 = (r10 + (-0.0))
			r10 = fma(0, r8, r6)
			r8 = (r13 + (-0.0))
			r13 = clamp(r8, 0.0, 1.0)
			r8 = abs(r5)
			r5 = (r8 + (-0.0))
			r8 = r5
			K[28] = r12
			if r11 then
				r12 = (r17 * D[9][2])
				r6 = r12
			else
				r6 = 0.25
			end
			K[22] = r6
			if r11 then
				r6 = (r17 * D[10][2])
				r12 = r6
			else
				r12 = 0
			end
			r6 = fma(0, r14, r22)
			K[14] = r12
			if r20 then
				r12 = (r18 * D[8][3])
				r16 = r12
			end
			r12 = (r13 + r2)
			r13 = fma(0, r5, r10)
			K[10] = r16
			if r7 then
				r16 = (r15 * D[8][1])
				r19 = r16
			end
			K[30] = r19
			if r7 then
				r19 = (r15 * D[10][1])
				r8 = r19
			end
			K[24] = r8
			if r11 then
				r8 = (r17 * D[8][2])
				r17 = r8
			else
				r17 = 0
			end
			K[25] = r17
			if r20 then
				r17 = (r18 * D[9][3])
				r8 = r17
			else
				r8 = 0
			end
			K[11] = r8
			if r20 then
				r8 = (r18 * D[10][3])
				r21 = r8
			end
			K[20] = r21
			if (not r7) then
				K[24] = 0
			end
			if (not r7) then
				K[28] = 0
			end
			if (not r7) then
				K[30] = 0
			end
			if (not r11) then
				K[14] = 0
			end
			if (not r11) then
				K[22] = 0
			end
			if (not r11) then
				K[25] = 0
			end
			if (not r20) then
				K[20] = 0
			end
			if (not r20) then
				K[11] = 0
			end
			if (not r20) then
				K[10] = 0
			end
			r20 = (1.0 / r3)
			r3 = (r1 * r20)
			r20 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r7 = (r4 * 2.0)
			r21 = (r3 + (-0.12999999523162842))
			r8 = floor(r7)
			r7 = (r3 >= 0)
			r18 = (r7 and 1.0 or 0.0)
			r7 = (r20 * 2.0)
			r17 = floor(r7)
			r7 = (r8 < 0.0)
			r19 = (r7 and 1.0 or 0.0)
			r7 = fma(0.94117618184603991, r21, 0.68000000715255737)
			r15 = (r11 * 2.0)
			r16 = fma(0, r21, 1)
			r5 = floor(r15)
			r15 = (r8 > 0.0)
			r8 = (r15 and 1.0 or 0.0)
			r15 = (r3 + 0)
			r10 = fma(0.94117618184603991, r21, 0.68000000715255737)
			r21 = fma(r18, (-1), 1)
			r2 = (r17 < 0.0)
			r22 = (r2 and 1.0 or 0.0)
			r2 = (0.0 - r19)
			r19 = (r2 + r8)
			r2 = (r17 > 0.0)
			r17 = (r2 and 1.0 or 0.0)
			r2 = fma(r15, 1.3076924840374171, 0.50999999046325684)
			r8 = (r5 < 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = fma(r15, 0, 1)
			r9 = (r5 > 0.0)
			r5 = (r9 and 1.0 or 0.0)
			r9 = fma(r15, 1.3076924840374171, 0.50999999046325684)
			r15 = (r3 + (-0.30000001192092896))
			r23 = (r3 + (-0.60000002384185791))
			r24 = (r19 * 0)
			r19 = (0.0 - r14)
			r14 = (r19 + r5)
			r19 = (r4 + r20)
			r5 = fma(r15, 0.40000000000000002, 0.8399999737739563)
			r25 = fma(r15, 0, 1)
			r26 = fma(r15, 0.40000000000000002, 0.8399999737739563)
			r15 = fma(r23, 0.10000005960464833, 0.95999997854232788)
			r27 = fma(r23, 0, 1)
			r28 = fma(r23, 0.10000005960464833, 0.95999997854232788)
			r23 = (r20 + r11)
			r29 = (r4 + r11)
			r30 = fma(r19, 0.5, (-0.5))
			r19 = fma(r23, 0.5, (-0.5))
			r23 = fma(r29, 0.5, (-0.5))
			r29 = A.InitRotateAttr[1]
			r31 = A.InitRotateAttr[2]
			r32 = A.InitRotateAttr[3]
			r33 = (r3 >= 0.12999999523162842)
			r34 = (r33 and 1.0 or 0.0)
			r33 = fma(r18, (-0.50999999046325684), 0.50999999046325684)
			r35 = fma(r18, (-0.50999999046325684), 0.50999999046325684)
			r36 = (r19 * 0)
			r19 = (0.0 - r34)
			r37 = fma(r18, r19, r18)
			r18 = (0.0 - r22)
			r22 = (r18 + r17)
			r17 = (r23 * 0)
			r23 = (r30 * 0)
			r30 = (r3 >= 0.30000001192092896)
			r18 = (r30 and 1.0 or 0.0)
			r30 = fma(r36, 2.0, 0.087266460061073303)
			r36 = fma(r2, r37, r33)
			r33 = fma(r8, r37, r21)
			r21 = fma(r17, 2.0, 0)
			r17 = fma(r9, r37, r35)
			r37 = (0.0 - r18)
			r35 = fma(r34, r37, r34)
			r34 = fma(r23, 2.0, 0)
			r23 = (r3 >= 0.60000002384185791)
			r37 = (r23 and 1.0 or 0.0)
			r23 = (r21 * r24)
			r9 = (r24 * r32)
			r24 = fma(r10, r35, r17)
			r10 = (r22 * 0)
			r22 = (0.0 - r37)
			r17 = fma(r18, r22, r18)
			r18 = fma(r7, r35, r36)
			r7 = fma(r16, r35, r33)
			r16 = fma(r9, (-2.0), r32)
			r32 = (r3 >= 1)
			r3 = (r32 and 1.0 or 0.0)
			r32 = (r14 * 0)
			r14 = fma(r26, r17, r24)
			r26 = A.ScaleAttr[2]
			r24 = (r34 * r10)
			r9 = (r10 * r29)
			r10 = fma(r5, r17, r18)
			r18 = fma(r25, r17, r7)
			r7 = (0.0 - r3)
			r17 = fma(r37, r7, r37)
			r37 = (r30 * r32)
			r7 = (r32 * r31)
			r32 = fma(r9, (-2.0), r29)
			r9 = (r4 + (-0.5))
			r4 = fma(r15, r17, r10)
			r10 = fma(r27, r17, r18)
			r18 = fma(r7, (-2.0), r31)
			r31 = fma(r24, (-2.0), r34)
			r34 = fma(r37, (-2.0), r30)
			r30 = (r20 + (-0.5))
			r20 = fma(r9, 0, r32)
			r9 = A.ScaleAttr[3]
			r32 = fma(r3, 1, r4)
			r4 = fma(r3, 1, r10)
			r10 = (r11 + (-0.5))
			r11 = fma(r30, 0, r18)
			r30 = A.ScaleAttr[4]
			r18 = fma(r28, r17, r14)
			r17 = (r12 * r32)
			r12 = (r4 * r26)
			r26 = fma(r23, (-2.0), r21)
			r23 = fma(r10, 0, r16)
			r16 = (r1 + D[2][4])
			r10 = fma(r31, r1, r20)
			r20 = fma(r3, 1, r18)
			r3 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r21 = (r6 * r17)
			r6 = (r13 * r12)
			r13 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r4 = fma(r26, r1, r23)
			r23 = fma(r34, r1, r11)
			r11 = (r16 * r16)
			r34 = cos(r10)
			r1 = cos(r4)
			r26 = sin(r10)
			r10 = (r11 * 0)
			r11 = sin(r4)
			K[27] = (r6 * D[3][3])
			r6 = cos(r23)
			r4 = (r20 * r9)
			r9 = sin(r23)
			K[7] = (r21 * D[3][2])
			r21 = (r10 * 0.5)
			r23 = (r21 * (-1))
			r21 = (r10 * 0.5)
			r20 = (r21 * 0)
			r21 = (r10 * 0.5)
			r10 = (r21 * 0)
			r21 = fma(r16, r3, r10)
			K[12] = (r4 * D[3][4])
			r4 = (r34 * r6)
			r10 = (r26 * r9)
			K[17] = (r1 * r34)
			K[16] = (r1 * r6)
			K[19] = (0.0 - r11)
			r3 = fma(r16, r18, r23)
			r23 = (r34 * r9)
			K[23] = fma(r11, r4, r10)
			r34 = (r26 * r6)
			K[26] = (r1 * r9)
			K[29] = (r1 * r26)
			r1 = (0.0 - r34)
			K[21] = fma(r11, r23, r1)
			r1 = fma(r21, r30, r13)
			r21 = (0.0 - r23)
			K[8] = fma(r11, r34, r21)
			r34 = fma(r3, r30, r12)
			r3 = fma(r16, r31, r20)
			K[9] = fma(r11, r10, r4)
			r11 = (r1 * D[4][1])
			r4 = (r1 * D[6][1])
			r10 = (r1 * D[5][1])
			r1 = fma(r3, r30, r17)
			r30 = fma(r34, D[4][2], r11)
			r11 = fma(r34, D[5][2], r10)
			r10 = fma(r34, D[6][2], r4)
			r4 = fma(r1, D[4][3], r30)
			r30 = fma(r1, D[5][3], r11)
			r11 = fma(r1, D[6][3], r10)
			K[18] = (r4 + D[4][4])
			K[13] = (r30 + D[5][4])
			K[15] = (r11 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[27] * r5)
			r5 = (K[7] * r8)
			r8 = (r6 * K[19])
			r9 = (r6 * K[17])
			r10 = (K[12] * r7)
			r7 = fma(r5, K[16], r8)
			r8 = fma(r5, K[23], r9)
			r9 = fma(K[26], r10, r7)
			r7 = (r6 * K[29])
			r11 = fma(K[21], r10, r8)
			r8 = (0.0 + r9)
			r9 = (0.0 * r6)
			r6 = fma(r5, K[8], r7)
			r7 = (0.0 + r11)
			r11 = (r8 * K[30])
			r12 = fma(0.0, r5, r9)
			r9 = fma(K[9], r10, r6)
			r6 = (r8 * K[28])
			r5 = fma(r7, K[25], r11)
			r11 = (r8 * K[24])
			r8 = (0.0 + r9)
			r9 = fma(0.0, r10, r12)
			r12 = fma(r7, K[22], r6)
			r6 = fma(r7, K[14], r11)
			r11 = fma(r8, K[10], r5)
			r5 = (r9 + 1.0)
			r9 = fma(r8, K[20], r6)
			r6 = fma(r8, K[11], r12)
			r12 = fma(K[18], r5, r11)
			r11 = fma(K[15], r5, r9)
			r9 = fma(K[13], r5, r6)
			r6 = (r12 * W[10][1])
			r5 = (r12 * W[9][1])
			r8 = (r12 * W[8][1])
			r7 = (r12 * W[11][1])
			r12 = fma(r9, W[10][2], r6)
			r6 = fma(r9, W[9][2], r5)
			r5 = fma(r9, W[8][2], r8)
			r8 = fma(r9, W[11][2], r7)
			r7 = fma(r11, W[10][3], r12)
			r12 = fma(r11, W[9][3], r6)
			r6 = fma(r11, W[8][3], r5)
			r5 = fma(r11, W[11][3], r8)
			r8 = (r7 + W[10][4])
			r7 = (r12 + W[9][4])
			r12 = (r6 + W[8][4])
			r6 = (r5 + W[11][4])
			r4 = r12
			r3 = r7
			r1 = r8
			r2 = r6
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

