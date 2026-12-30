-- oink.industries
-- lua source: lua/zarev/vp/za0341/ew0341_bullet__core_light.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r3 = A.RandomAttr[3]
			r4 = (r1 + 0)
			r5 = A.RandomAttr[2]
			r6 = (D[9][1] * D[9][1])
			r7 = (r2 * 0)
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(0.10000000000000001, r4, r7)
			r7 = A.ScaleAttr[1]
			r4 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = floor(r6)
			r11 = (D[8][1] * D[8][1])
			r12 = mn(0.0, r2)
			r13 = fma(D[8][2], D[8][2], r11)
			r11 = (r12 + (-0.0))
			r12 = clamp(r11, 0.0, 1.0)
			r11 = (r9 * 1)
			r9 = (r3 * 2.0)
			r14 = floor(r9)
			r9 = (r4 * 1)
			r4 = (r12 + r7)
			r7 = (r5 * 2.0)
			r12 = floor(r7)
			r7 = (D[10][1] * D[10][1])
			r15 = (0.0 - r10)
			r10 = (r6 + r15)
			r15 = (r6 * 6.28318548)
			r6 = fma(D[10][2], D[10][2], r7)
			r7 = (r2 + r5)
			r16 = (r14 > 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r14 < 0.0)
			r14 = (r16 and 1.0 or 0.0)
			r16 = fma(r7, 0.5, (-0.5))
			r7 = (0.0 - r14)
			r14 = (r17 + r7)
			r17 = (r12 > 0.0)
			r7 = (r17 and 1.0 or 0.0)
			r17 = fma(D[9][3], D[9][3], r8)
			r8 = (r12 < 0.0)
			r12 = (r8 and 1.0 or 0.0)
			r8 = sqrt(r17)
			r18 = fma(D[8][3], D[8][3], r13)
			r13 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r13)
			r19 = (r16 * 0)
			r16 = (r5 + r3)
			r20 = (r2 + r3)
			r21 = (0.0 - r12)
			r12 = (r7 + r21)
			r7 = (r2 * 2.0)
			r21 = floor(r7)
			r7 = fma(r19, 2.0, 0)
			r19 = fma(r16, 0.5, (-0.5))
			r16 = fma(r20, 0.5, (-0.5))
			r20 = r18
			r22 = r17
			r23 = (r19 * 0)
			r19 = (r16 * 0.087266460061073303)
			r16 = sqrt(r18)
			r24 = (r21 > 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(r23, 2.0, 0)
			r23 = fma(r19, 2.0, 0.087266460061073303)
			r19 = (r21 < 0.0)
			r21 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r21)
			r21 = (r25 + r19)
			K[8] = (r6 > 0.0)
			r6 = (r12 * 0)
			r12 = cos(r15)
			K[31] = (r16 > 0.0)
			r16 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			K[21] = (r8 > 0.0)
			r8 = (r10 >= 0.5)
			r19 = (r8 and 1.0 or 0.0)
			r8 = (r14 * 0)
			r14 = (r21 * 0)
			r21 = (r1 + D[2][4])
			r26 = fma(r10, (-0.10000000149011612), 1.0)
			r10 = fma(r19, (-0.10000000149011612), 0.10000000149011612)
			r19 = fma(r12, 0.5, 0.5)
			r12 = (r7 * r6)
			r27 = (r24 * r8)
			r28 = (r23 * r14)
			r29 = fma(r19, (-0.10000000149011612), 1.0)
			r19 = fma(r12, (-2.0), r7)
			r7 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r30 = A.LocalVecAttr[3]
			r31 = (r21 * r21)
			r32 = fma(r27, (-2.0), r24)
			r24 = (r6 * r16)
			r6 = fma(r28, (-2.0), r23)
			r23 = (r14 * r25)
			r14 = (r8 * r15)
			r8 = (r31 * 0)
			r31 = fma(r24, (-2.0), r16)
			r16 = fma(r23, (-2.0), r25)
			r23 = fma(r14, (-2.0), r15)
			r14 = (r8 * 0.5)
			r15 = (r14 * (-1))
			r14 = (r8 * 0.5)
			r25 = (r14 * 0)
			r14 = (r8 * 0.5)
			r8 = (r14 * 0)
			r14 = (r29 * 1)
			r29 = abs(r26)
			r26 = (r29 + (-0.0))
			r29 = (r3 + (-0.5))
			r3 = (r5 + (-0.5))
			r5 = (r2 + (-0.5))
			r2 = fma(r29, 6.2657318115234375, r16)
			r29 = fma(r3, 0, r23)
			r3 = A.ScaleAttr[4]
			r23 = fma(r5, 1.5707963705062866, r31)
			r31 = fma(0, r26, r14)
			r26 = fma(r21, r12, r15)
			r12 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r5 = fma(r21, r7, r25)
			r25 = fma(r21, r30, r8)
			r21 = (0.0 - r10)
			r10 = (r21 + 1.0)
			r21 = fma(r19, r1, r23)
			r23 = fma(r6, r1, r2)
			r6 = fma(r32, r1, r29)
			r32 = abs(r10)
			r10 = (r32 + (-0.0))
			r32 = fma(r5, r3, r12)
			r12 = fma(0, r10, r31)
			r10 = (r4 * 1)
			r4 = cos(r6)
			r31 = sin(r6)
			r6 = fma(r26, r3, r15)
			r15 = fma(r25, r3, r14)
			r14 = sin(r21)
			r25 = cos(r23)
			r3 = cos(r21)
			r21 = (r12 * r10)
			r10 = sin(r23)
			r23 = (r12 * r11)
			r11 = (r12 * r9)
			r12 = (r32 * D[6][1])
			r9 = (r32 * D[4][1])
			r26 = (r32 * D[5][1])
			r32 = fma(r6, D[6][2], r12)
			r12 = fma(r6, D[4][2], r9)
			r9 = fma(r6, D[5][2], r26)
			r26 = (r25 * r3)
			r6 = (r25 * r14)
			K[12] = (r25 * r4)
			r25 = (r10 * r14)
			r5 = (r10 * r3)
			K[15] = (r10 * r4)
			K[32] = (r14 * r4)
			K[20] = (r3 * r4)
			K[19] = (r11 * D[3][3])
			K[18] = (r21 * D[3][2])
			K[17] = (r23 * D[3][4])
			r23 = fma(r15, D[4][3], r12)
			K[33] = fma(r31, r26, r25)
			r12 = (0.0 - r5)
			K[24] = fma(r31, r6, r12)
			K[29] = fma(r31, r25, r26)
			r25 = (0.0 - r6)
			K[7] = fma(r31, r5, r25)
			r5 = K[24]
			if K[31] then
				r25 = rsq(r18)
				r5 = r25
			end
			r25 = r5
			if K[21] then
				r18 = rsq(r17)
				r17 = r18
			else
				r17 = 0
			end
			K[28] = (0.0 - r31)
			r31 = fma(r15, D[6][3], r32)
			if K[31] then
				K[30] = (r5 * D[8][1])
			end
			if K[8] then
				r32 = rsq(r13)
				r13 = r32
			else
				r13 = 0
			end
			if K[31] then
				r32 = (r5 * D[9][1])
				r20 = r32
			end
			K[11] = r20
			if (not K[31]) then
				K[11] = 0
			end
			if K[31] then
				K[14] = (r5 * D[10][1])
			end
			if K[21] then
				K[27] = (r17 * D[8][2])
			end
			if K[21] then
				K[23] = (r17 * D[10][2])
			end
			if K[8] then
				r5 = (r13 * D[8][3])
				r25 = r5
			end
			K[26] = r25
			if (not K[8]) then
				K[26] = 0
			end
			if K[21] then
				r25 = (r17 * D[9][2])
				r22 = r25
			end
			K[9] = r22
			if (not K[21]) then
				K[9] = 0
			end
			r22 = fma(r15, D[5][3], r9)
			if K[8] then
				K[10] = (r13 * D[9][3])
			end
			K[25] = (r23 + D[4][4])
			if K[8] then
				K[13] = (r13 * D[10][3])
			end
			K[22] = (r22 + D[5][4])
			K[16] = (r31 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[19] * r8)
			r8 = (K[18] * r6)
			r6 = (K[17] * r7)
			r7 = (r5 * K[32])
			r9 = (r5 * K[24])
			r10 = r6
			r11 = (r5 * K[29])
			r12 = (0.0 * r5)
			r5 = fma(r8, K[28], r7)
			r7 = fma(r8, K[12], r9)
			r9 = fma(r8, K[15], r11)
			r11 = fma(0.0, r8, r12)
			r8 = fma(K[33], r6, r7)
			r12 = fma(K[7], r6, r9)
			r13 = r7
			r7 = r9
			r9 = r12
			if K[31] then
				r13 = K[30]
			end
			r14 = r13
			if (not K[31]) then
				r14 = 0
			end
			r13 = (0.0 + r8)
			r8 = r14
			r15 = fma(K[20], r6, r5)
			r5 = fma(0.0, r6, r11)
			if K[31] then
				r7 = K[14]
			end
			r6 = r7
			if (not K[31]) then
				r6 = 0
			end
			if K[21] then
				r10 = K[27]
			end
			r7 = r10
			if (not K[21]) then
				r7 = 0
			end
			r10 = (0.0 + r12)
			r12 = (r13 * r14)
			r14 = (r13 * K[11])
			r11 = r7
			if K[21] then
				r8 = K[23]
			end
			r16 = (r13 * r6)
			r6 = r8
			if (not K[21]) then
				r6 = 0
			end
			r8 = fma(r10, r7, r12)
			r7 = (0.0 + r15)
			r15 = fma(r10, r6, r16)
			r6 = fma(r7, K[26], r8)
			if K[8] then
				r9 = K[10]
			end
			r8 = fma(r10, K[9], r14)
			r14 = r9
			if (not K[8]) then
				r14 = 0
			end
			r9 = (r5 + 1.0)
			if K[8] then
				r11 = K[13]
			end
			r5 = r11
			if (not K[8]) then
				r5 = 0
			end
			r11 = fma(r7, r14, r8)
			r14 = fma(K[25], r9, r6)
			r6 = fma(r7, r5, r15)
			r7 = fma(K[22], r9, r11)
			r11 = (r14 * W[0][1])
			r5 = (r14 * W[1][1])
			r15 = fma(K[16], r9, r6)
			r6 = (r14 * W[2][1])
			r9 = fma(r7, W[0][2], r11)
			r11 = fma(r7, W[1][2], r5)
			r5 = fma(r7, W[2][2], r6)
			r6 = fma(r15, W[0][3], r9)
			r9 = (r14 * W[3][1])
			r8 = fma(r15, W[1][3], r11)
			r11 = fma(r15, W[2][3], r5)
			r5 = (r6 + W[0][4])
			r6 = fma(r7, W[3][2], r9)
			r9 = (r8 + W[1][4])
			r8 = (r11 + W[2][4])
			r11 = (r5 * W[7][1])
			r10 = fma(r15, W[3][3], r6)
			r6 = (r8 + 0.60000002384185791)
			r8 = fma(r9, W[7][2], r11)
			r11 = (r5 * W[6][1])
			r5 = (r10 + W[3][4])
			r10 = fma(r6, W[7][3], r8)
			r8 = fma(r9, W[6][2], r11)
			r11 = (r14 * W[8][1])
			r9 = fma(r5, W[7][4], r10)
			r10 = (1.0 / r9)
			r9 = (r14 * W[9][1])
			r16 = (r14 * W[11][1])
			r14 = fma(r6, W[6][3], r8)
			r8 = fma(r7, W[8][2], r11)
			r11 = fma(r7, W[9][2], r9)
			r9 = fma(r7, W[11][2], r16)
			r7 = fma(r5, W[6][4], r14)
			r5 = fma(r15, W[9][3], r11)
			r11 = fma(r15, W[11][3], r9)
			r9 = (r7 * r10)
			r7 = fma(r15, W[8][3], r8)
			r8 = (r5 + W[9][4])
			r5 = (r7 + W[8][4])
			r7 = (r11 + W[11][4])
			r11 = (r9 * r7)
			r3 = r5
			r4 = r8
			r1 = r11
			r2 = r7
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

