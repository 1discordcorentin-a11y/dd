-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_beam__dust_base.lua
local H = ...
local abs = H.abs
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = (D[8][1] * D[8][1])
			r5 = A.RandomAttr[3]
			r6 = fma(D[8][2], D[8][2], r4)
			r4 = A.ScaleAttr[1]
			r7 = A.ScaleAttr[2]
			r8 = A.ScaleAttr[3]
			r9 = (r8 * 1)
			K[11] = (r9 * D[3][4])
			r9 = (r1 + 0)
			r8 = (r7 * 1)
			r7 = (r2 * 0)
			r10 = fma(r9, 0.083333333333333329, r7)
			r7 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r7)
			r9 = (r1 + 0)
			r11 = (D[9][1] * D[9][1])
			r12 = (r2 * 0)
			r13 = (D[10][1] * D[10][1])
			r14 = (r3 * 2.0)
			r15 = mn(0.0, r2)
			r16 = floor(r14)
			r14 = (r1 * 0)
			r17 = (r6 > 0.0)
			r6 = fma(D[9][2], D[9][2], r11)
			r11 = fma(D[10][2], D[10][2], r13)
			r13 = r7
			if r17 then
				r18 = rsq(r7)
				r13 = r18
			end
			r18 = fma(0.050000000000000003, r9, r12)
			r12 = exp2(r14)
			r14 = fma(D[9][3], D[9][3], r6)
			r6 = (r15 + (-0.0))
			r15 = clamp(r6, 0.0, 1.0)
			r6 = sqrt(r14)
			r9 = (r15 + r4)
			r4 = (r16 < 0.0)
			r15 = (r4 and 1.0 or 0.0)
			r4 = r12
			r12 = r14
			r7 = (r16 > 0.0)
			r16 = (r7 and 1.0 or 0.0)
			r7 = fma(D[10][3], D[10][3], r11)
			r11 = r7
			if r17 then
				r19 = (r13 * D[10][1])
				r4 = r19
			end
			r19 = (r6 > 0.0)
			r6 = (0.0 - r15)
			r15 = (r6 + r16)
			r6 = sqrt(r7)
			K[30] = r4
			if r17 then
				r4 = (r13 * D[9][1])
				r16 = r4
			else
				r16 = 0
			end
			K[24] = r16
			if r17 then
				r16 = (r13 * D[8][1])
				r13 = r16
			else
				r13 = 0
			end
			K[21] = r13
			r13 = (r5 * 2.0)
			r16 = floor(r13)
			r13 = (r2 * 2.0)
			r4 = floor(r13)
			r13 = (r1 + D[2][4])
			if (not r17) then
				K[30] = 0
			end
			if (not r17) then
				K[24] = 0
			end
			if (not r17) then
				K[21] = 0
			end
			r17 = (r6 > 0.0)
			r6 = (r16 < 0.0)
			r20 = (r6 and 1.0 or 0.0)
			r6 = (r16 > 0.0)
			r16 = (r6 and 1.0 or 0.0)
			r6 = (r13 * r13)
			r21 = (r4 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r6 * 0)
			r6 = (r4 > 0.0)
			r4 = (r6 and 1.0 or 0.0)
			r6 = (0.0 - r20)
			r20 = (r6 + r16)
			r6 = (0.0 - r22)
			r22 = (r6 + r4)
			r6 = (r21 * 0.5)
			r4 = (r6 * (-1))
			r6 = (r21 * 0.5)
			r16 = (r6 * 0)
			r6 = (r21 * 0.5)
			r21 = (r6 * 0)
			r6 = (r2 + r3)
			r23 = (r3 + r5)
			r24 = (r2 + r5)
			r25 = fma(r6, 0.5, (-0.5))
			r6 = fma(r23, 0.5, (-0.5))
			r23 = fma(r24, 0.5, (-0.5))
			r24 = floor(r10)
			r26 = (r25 * 0)
			r25 = (r5 + (-0.5))
			r27 = (r6 * 0)
			r6 = floor(r18)
			r28 = (r23 * 0)
			r23 = (0.0 - r24)
			r24 = (r10 + r23)
			r23 = (r10 * 6.28318548)
			r10 = (r22 * 0)
			r22 = fma(r26, 2.0, 0)
			r26 = (0.0 - r6)
			r6 = (r18 + r26)
			r26 = (r18 * 6.28318548)
			r18 = (r15 * 0)
			r15 = (r20 * 0)
			r20 = fma(r27, 2.0, 0.087266460061073303)
			r27 = fma(r28, 2.0, 0)
			r28 = cos(r23)
			r23 = A.InitRotateAttr[1]
			r29 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r31 = (r9 * 1)
			r9 = cos(r26)
			r26 = (r24 >= 0.5)
			r32 = (r26 and 1.0 or 0.0)
			r26 = (r6 >= 0.5)
			r33 = (r26 and 1.0 or 0.0)
			r26 = fma(r32, (-0.20000000298023224), 0.20000000298023224)
			r32 = fma(r6, 0, 1.0)
			r6 = fma(r28, 0.5, 0.5)
			r28 = (r22 * r18)
			r34 = (r27 * r10)
			r35 = fma(r33, 0, 0)
			r33 = (r20 * r15)
			r36 = fma(r9, 0.5, 0.5)
			r9 = fma(r24, (-0.20000000298023224), 1.0)
			r24 = fma(r6, (-0.20000000298023224), 1.0)
			r6 = fma(r28, (-2.0), r22)
			r22 = fma(r33, (-2.0), r20)
			r33 = fma(r34, (-2.0), r27)
			r34 = (r18 * r23)
			r18 = fma(r36, 0, 1.0)
			r36 = (r10 * r30)
			r10 = (r15 * r29)
			r15 = (0.0 - r26)
			r26 = (r15 + 1.0)
			r15 = fma(r34, (-2.0), r23)
			r34 = fma(r36, (-2.0), r30)
			r36 = fma(r10, (-2.0), r29)
			r10 = A.LocalVecAttr[1]
			r29 = A.LocalVecAttr[2]
			r30 = A.LocalVecAttr[3]
			r23 = (r2 + (-0.5))
			r27 = (r3 + (-0.5))
			r20 = (r18 * 1)
			r18 = abs(r32)
			r32 = (r18 + (-0.0))
			r18 = fma(r23, 0, r15)
			r15 = A.ScaleAttr[4]
			r23 = fma(r27, 0, r36)
			r27 = fma(r25, 0, r34)
			r25 = (r24 * 1)
			r24 = abs(r9)
			r9 = (r24 + (-0.0))
			r24 = A.LocalPosAttr[1]
			r34 = A.LocalPosAttr[2]
			r36 = A.LocalPosAttr[3]
			r28 = (0.0 - r35)
			r35 = (r28 + 1.0)
			r28 = fma(r13, r29, r4)
			r4 = fma(r13, r30, r16)
			r30 = fma(0, r9, r25)
			r9 = abs(r26)
			r26 = (r9 + (-0.0))
			r9 = fma(0, r32, r20)
			r20 = abs(r35)
			r35 = (r20 + (-0.0))
			r20 = fma(r13, r10, r21)
			r13 = fma(0, r26, r30)
			r30 = fma(0, r35, r9)
			r35 = fma(r22, r1, r23)
			r22 = fma(r6, r1, r18)
			r6 = fma(r33, r1, r27)
			r27 = fma(r20, r15, r24)
			r20 = fma(r28, r15, r34)
			r28 = fma(r4, r15, r36)
			r36 = (r13 * r31)
			r13 = (r30 * r8)
			r30 = fma(r5, 0, 0.10000000149011612)
			r5 = fma(r3, 0, 0.30000001192092896)
			r8 = cos(r22)
			r31 = sin(r22)
			r22 = cos(r6)
			r4 = cos(r35)
			r15 = sin(r35)
			r35 = (r27 * D[6][1])
			r34 = (r27 * D[4][1])
			r24 = r30
			r30 = r5
			r5 = (r27 * D[5][1])
			r27 = fma(r20, D[5][2], r5)
			r5 = sin(r6)
			r6 = fma(r20, D[4][2], r34)
			K[20] = (r22 * r31)
			r34 = (r31 * r4)
			if r19 then
				r1 = rsq(r14)
				r12 = r1
			end
			r1 = (r31 * r15)
			r31 = r12
			if r17 then
				r14 = rsq(r7)
				r11 = r14
			end
			r14 = fma(r20, D[6][2], r35)
			K[29] = (r22 * r8)
			K[26] = (r22 * r4)
			K[25] = (r22 * r15)
			K[28] = (r36 * D[3][2])
			r36 = (r8 * r4)
			r4 = fma(r28, D[5][3], r27)
			r27 = (r8 * r15)
			r15 = fma(r28, D[6][3], r14)
			r14 = fma(r28, D[4][3], r6)
			K[27] = (r13 * D[3][3])
			K[19] = fma(r5, r36, r1)
			K[18] = fma(r5, r1, r36)
			r1 = (0.0 - r27)
			K[17] = fma(r5, r34, r1)
			r1 = (0.0 - r34)
			K[16] = fma(r5, r27, r1)
			r1 = fma(r2, 0, 1)
			r2 = fma(r3, 0, 0.15000000596046448)
			K[7] = (0.0 - r5)
			r5 = r2
			r2 = K[16]
			r3 = r1
			if r19 then
				r1 = (r12 * D[10][2])
				r24 = r1
			end
			K[14] = r24
			if r19 then
				r24 = (r12 * D[9][2])
				r30 = r24
			end
			K[23] = r30
			if r19 then
				r30 = (r12 * D[8][2])
				r5 = r30
			end
			K[15] = r5
			if r17 then
				r5 = (r11 * D[8][3])
				r2 = r5
			end
			K[12] = r2
			if r17 then
				r2 = (r11 * D[9][3])
				r3 = r2
			end
			K[10] = r3
			if r17 then
				r3 = (r11 * D[10][3])
				r31 = r3
			end
			K[9] = r31
			if (not r19) then
				K[14] = 0
			end
			if (not r19) then
				K[23] = 0
			end
			if (not r19) then
				K[15] = 0
			end
			if (not r17) then
				K[12] = 0
			end
			if (not r17) then
				K[9] = 0
			end
			if (not r17) then
				K[10] = 0
			end
			K[22] = (r14 + D[4][4])
			K[13] = (r4 + D[5][4])
			K[8] = (r15 + D[6][4])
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
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = (K[11] * r7)
			r7 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[28] * r6)
			r6 = (K[27] * r7)
			r7 = (r6 * K[7])
			r9 = (r6 * K[29])
			r10 = (r6 * K[20])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[26], r7)
			r7 = fma(r5, K[19], r9)
			r9 = fma(r5, K[17], r10)
			r10 = fma(0.0, r5, r11)
			r11 = fma(K[25], r8, r6)
			r6 = fma(K[16], r8, r7)
			r7 = (0.0 + r11)
			r11 = fma(K[18], r8, r9)
			r9 = fma(0.0, r8, r10)
			r8 = (0.0 + r6)
			r6 = (r7 * K[21])
			r10 = (r7 * K[24])
			r5 = (r7 * K[30])
			r7 = fma(r8, K[15], r6)
			r6 = (0.0 + r11)
			r11 = fma(r8, K[23], r10)
			r10 = fma(r8, K[14], r5)
			r5 = fma(r6, K[12], r7)
			r7 = (r9 + 1.0)
			r9 = fma(r6, K[9], r10)
			r10 = fma(r6, K[10], r11)
			r11 = fma(K[22], r7, r5)
			r5 = fma(K[13], r7, r10)
			r10 = fma(K[8], r7, r9)
			r9 = (r11 * W[10][1])
			r7 = (r11 * W[9][1])
			r6 = (r11 * W[11][1])
			r8 = (r11 * W[8][1])
			r11 = fma(r5, W[10][2], r9)
			r9 = fma(r5, W[9][2], r7)
			r7 = fma(r5, W[11][2], r6)
			r6 = fma(r5, W[8][2], r8)
			r8 = fma(r10, W[10][3], r11)
			r11 = fma(r10, W[8][3], r6)
			r6 = fma(r10, W[11][3], r7)
			r7 = fma(r10, W[9][3], r9)
			r9 = (r8 + W[10][4])
			r8 = (r11 + W[8][4])
			r11 = (r6 + W[11][4])
			r6 = (r7 + W[9][4])
			r2 = r8
			r3 = r6
			r1 = r9
			r4 = r11
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

