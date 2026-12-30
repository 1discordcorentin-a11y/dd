-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_beam__core.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			K[28] = (r9 * D[3][4])
			r9 = (r7 * 1)
			r7 = (r3 * 2.0)
			r8 = floor(r7)
			r7 = (r1 + 0)
			r10 = (r2 * 0)
			r11 = fma(r7, 0.10000000000000001, r10)
			r7 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r7)
			r10 = (r1 + 0)
			r12 = (r2 * 0)
			r13 = (D[9][1] * D[9][1])
			r14 = (D[10][1] * D[10][1])
			r15 = mn(0.0, r2)
			r16 = fma(0.050000000000000003, r10, r12)
			r12 = (r1 * 0)
			r10 = fma(D[9][2], D[9][2], r13)
			r13 = (r6 > 0.0)
			r6 = fma(D[10][2], D[10][2], r14)
			r14 = (r15 + (-0.0))
			r15 = clamp(r14, 0.0, 1.0)
			r14 = r7
			r17 = D[10][2]
			if r13 then
				r18 = rsq(r7)
				r14 = r18
			end
			r18 = fma(D[9][3], D[9][3], r10)
			r10 = exp2(r12)
			r12 = (r15 + r4)
			r15 = sqrt(r18)
			r4 = r17
			r17 = r10
			r10 = (r1 + D[2][4])
			r7 = (r8 < 0.0)
			r19 = (r7 and 1.0 or 0.0)
			r7 = (r8 > 0.0)
			r8 = (r7 and 1.0 or 0.0)
			r7 = fma(D[10][3], D[10][3], r6)
			r6 = r7
			if r13 then
				r20 = (r14 * D[10][1])
				r21 = r20
			else
				r21 = 0
			end
			r20 = (0.0 - r19)
			r19 = (r20 + r8)
			K[10] = r21
			if r13 then
				r21 = (r14 * D[9][1])
				r4 = r21
			end
			K[25] = r4
			if r13 then
				r4 = (r14 * D[8][1])
				r17 = r4
			end
			r4 = sqrt(r7)
			r14 = (r2 * 2.0)
			K[12] = (r15 > 0.0)
			r15 = floor(r14)
			r14 = (r5 * 2.0)
			r21 = floor(r14)
			K[8] = r17
			if (not r13) then
				K[10] = 0
			end
			if (not r13) then
				K[25] = 0
			end
			if (not r13) then
				K[8] = 0
			end
			r13 = (r4 > 0.0)
			r4 = (r10 * r10)
			r17 = (r21 < 0.0)
			r14 = (r17 and 1.0 or 0.0)
			r17 = (r21 > 0.0)
			r21 = (r17 and 1.0 or 0.0)
			r17 = (r15 < 0.0)
			r20 = (r17 and 1.0 or 0.0)
			r17 = (r4 * 0)
			r4 = (r15 > 0.0)
			r15 = (r4 and 1.0 or 0.0)
			r4 = (0.0 - r14)
			r14 = (r4 + r21)
			r4 = (0.0 - r20)
			r20 = (r4 + r15)
			r15 = (r17 * 0.5)
			r4 = (r15 * (-1))
			r15 = (r17 * 0.5)
			r21 = (r15 * 0)
			r15 = (r17 * 0.5)
			r17 = (r15 * 0)
			r15 = (r2 + r3)
			r8 = (r3 + r5)
			r22 = (r2 + r5)
			r23 = fma(r15, 0.5, (-0.5))
			r15 = fma(r8, 0.5, (-0.5))
			r8 = fma(r22, 0.5, (-0.5))
			r22 = floor(r11)
			r24 = (r23 * 0)
			r23 = floor(r16)
			r25 = (r15 * 0)
			r15 = (r3 + (-0.5))
			r3 = (r8 * 0)
			r8 = fma(r24, 2.0, 0)
			r24 = fma(r25, 2.0, 0.087266460061073303)
			r25 = (0.0 - r22)
			r22 = (r11 + r25)
			r25 = (0.0 - r23)
			r23 = (r16 + r25)
			r25 = (r11 * 6.28318548)
			r11 = (r16 * 6.28318548)
			r16 = (r20 * 0)
			r20 = fma(r3, 2.0, 0)
			r3 = (r19 * 0)
			r19 = (r14 * 0)
			r14 = (r5 + (-0.5))
			r5 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r28 = (r12 * 1)
			r12 = cos(r25)
			r25 = cos(r11)
			r11 = (r22 >= 0.5)
			r29 = (r11 and 1.0 or 0.0)
			r11 = (r23 >= 0.5)
			r30 = (r11 and 1.0 or 0.0)
			r11 = fma(r23, 0, 1.0)
			r23 = fma(r12, 0.5, 0.5)
			r12 = fma(r25, 0.5, 0.5)
			r25 = fma(r29, (-0.20000000298023224), 0.20000000298023224)
			r29 = fma(r22, (-0.20000000298023224), 1.0)
			r22 = fma(r23, (-0.20000000298023224), 1.0)
			r23 = fma(r12, 0, 1.0)
			r12 = fma(r30, 0, 0)
			r30 = (r8 * r3)
			r31 = (r24 * r19)
			r32 = (r20 * r16)
			r33 = (r3 * r5)
			r3 = (r19 * r26)
			r19 = (r16 * r27)
			r16 = fma(r31, (-2.0), r24)
			r24 = fma(r33, (-2.0), r5)
			r33 = fma(r3, (-2.0), r26)
			r3 = fma(r19, (-2.0), r27)
			r19 = A.LocalVecAttr[1]
			r27 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r5 = fma(r30, (-2.0), r8)
			r30 = fma(r32, (-2.0), r20)
			r20 = fma(r15, 0, r33)
			r15 = fma(r14, 0, r3)
			r14 = (r23 * 1)
			r23 = A.ScaleAttr[4]
			r3 = (r22 * 1)
			r22 = abs(r29)
			r29 = (r22 + (-0.0))
			r22 = A.LocalPosAttr[1]
			r33 = A.LocalPosAttr[2]
			r32 = A.LocalPosAttr[3]
			r8 = (r2 + (-0.5))
			r2 = abs(r11)
			r11 = (r2 + (-0.0))
			r2 = fma(r10, r26, r21)
			r26 = (0.0 - r25)
			r25 = (r26 + 1.0)
			r26 = (0.0 - r12)
			r12 = (r26 + 1.0)
			r26 = fma(r8, 0, r24)
			r24 = fma(r10, r19, r17)
			r19 = fma(0, r29, r3)
			r29 = fma(0, r11, r14)
			r11 = abs(r25)
			r25 = (r11 + (-0.0))
			r11 = abs(r12)
			r12 = (r11 + (-0.0))
			r11 = fma(0, r25, r19)
			r25 = fma(0, r12, r29)
			r12 = fma(r24, r23, r22)
			r24 = fma(r16, r1, r20)
			r16 = fma(r5, r1, r26)
			r5 = fma(r30, r1, r15)
			r1 = fma(r10, r27, r4)
			r27 = fma(r1, r23, r33)
			r1 = fma(r2, r23, r32)
			r2 = (r25 * r9)
			r25 = (r11 * r28)
			r11 = cos(r5)
			r28 = cos(r16)
			r9 = sin(r16)
			r16 = cos(r24)
			r32 = sin(r24)
			r24 = (r12 * D[6][1])
			r23 = (r12 * D[4][1])
			r33 = (r12 * D[5][1])
			r12 = fma(r27, D[6][2], r24)
			r24 = fma(r27, D[4][2], r23)
			r23 = fma(r27, D[5][2], r33)
			r33 = sin(r5)
			K[26] = (r11 * r9)
			r5 = (r9 * r16)
			r27 = (r9 * r32)
			K[29] = (r11 * r28)
			r9 = (r28 * r16)
			K[30] = (r11 * r16)
			K[31] = (r11 * r32)
			K[27] = (r25 * D[3][2])
			r25 = fma(r1, D[4][3], r24)
			r24 = fma(r1, D[6][3], r12)
			r12 = fma(r1, D[5][3], r23)
			K[24] = (r2 * D[3][3])
			r2 = (r28 * r32)
			r32 = (0.0 - r2)
			K[18] = fma(r33, r5, r32)
			K[17] = fma(r33, r9, r27)
			K[16] = fma(r33, r27, r9)
			r9 = (0.0 - r5)
			K[14] = fma(r33, r2, r9)
			K[13] = (0.0 - r33)
			r33 = K[30]
			if K[12] then
				r2 = rsq(r18)
				r33 = r2
			end
			r2 = r33
			if r13 then
				r18 = rsq(r7)
				r7 = r18
			else
				r7 = 0
			end
			r18 = r7
			if K[12] then
				K[21] = (r33 * D[10][2])
			end
			if K[12] then
				K[22] = (r33 * D[9][2])
			end
			if K[12] then
				r9 = (r33 * D[8][2])
				r2 = r9
			end
			K[23] = r2
			if (not K[12]) then
				K[23] = 0
			end
			if r13 then
				r2 = (r7 * D[8][3])
				r6 = r2
			end
			K[11] = r6
			if (not r13) then
				K[11] = 0
			end
			if r13 then
				r6 = (r7 * D[9][3])
				r2 = r6
			else
				r2 = 0
			end
			K[9] = r2
			if r13 then
				r2 = (r7 * D[10][3])
				r18 = r2
			end
			K[15] = r18
			if (not r13) then
				K[9] = 0
			end
			if (not r13) then
				K[15] = 0
			end
			K[7] = (r25 + D[4][4])
			K[19] = (r12 + D[5][4])
			K[20] = (r24 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = (K[28] * r7)
			r7 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = nx
			r9 = ny
			r10 = nz
			r11 = (K[27] * r6)
			r6 = (K[24] * r7)
			r7 = (K[26] * r9)
			r9 = (r6 * K[13])
			r12 = (r6 * K[26])
			r13 = fma(K[18], r5, r7)
			r5 = (r6 * K[29])
			r7 = (0.0 * r6)
			r6 = fma(r11, K[30], r9)
			r9 = r13
			r13 = r10
			r10 = fma(r11, K[18], r12)
			r12 = fma(r11, K[17], r5)
			r5 = fma(0.0, r11, r7)
			r11 = fma(K[31], r8, r6)
			r6 = fma(K[14], r8, r12)
			r12 = fma(K[16], r8, r10)
			r10 = fma(0.0, r8, r5)
			r8 = (0.0 + r11)
			if K[12] then
				r9 = K[21]
			end
			r11 = r9
			if K[12] then
				r13 = K[22]
			end
			r9 = r13
			r13 = (0.0 + r6)
			r6 = (r8 * K[8])
			if (not K[12]) then
				r11 = 0
			end
			if (not K[12]) then
				r9 = 0
			end
			r5 = (r8 * K[25])
			r7 = (r8 * K[10])
			r8 = fma(r13, K[23], r6)
			r6 = (0.0 + r12)
			r12 = fma(r13, r9, r5)
			r5 = fma(r13, r11, r7)
			r13 = fma(r6, K[11], r8)
			r8 = (r10 + 1.0)
			r10 = fma(r6, K[9], r12)
			r12 = fma(r6, K[15], r5)
			r6 = fma(K[7], r8, r13)
			r13 = fma(K[19], r8, r10)
			r10 = fma(K[20], r8, r12)
			r8 = (r6 * W[11][1])
			r12 = (r6 * W[10][1])
			r5 = (r6 * W[8][1])
			r11 = (r6 * W[9][1])
			r6 = fma(r13, W[11][2], r8)
			r8 = fma(r13, W[10][2], r12)
			r12 = fma(r13, W[8][2], r5)
			r5 = fma(r13, W[9][2], r11)
			r11 = fma(r10, W[11][3], r6)
			r6 = fma(r10, W[10][3], r8)
			r8 = fma(r10, W[8][3], r12)
			r12 = fma(r10, W[9][3], r5)
			r5 = (r11 + W[11][4])
			r11 = (r6 + W[10][4])
			r6 = (r8 + W[8][4])
			r8 = (r12 + W[9][4])
			r2 = r6
			r4 = r8
			r1 = r11
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

