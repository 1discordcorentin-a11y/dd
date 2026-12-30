-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_bullet__hit.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r4 + r5)
			r8 = (r5 + r2)
			r9 = (r4 + r2)
			r10 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = (r4 * 2.0)
			r11 = floor(r9)
			r9 = (r5 * 2.0)
			r12 = floor(r9)
			r9 = (r2 * 2.0)
			r13 = (r11 < 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = floor(r9)
			r9 = (r11 > 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (r3 + 0)
			r15 = (0.0 - r14)
			r14 = (r15 + r11)
			r15 = fma(r9, 0.62499999068677436, 1)
			r11 = fma(r9, 0.62499999068677436, 1)
			r16 = fma(r9, 0.62499999068677436, 1)
			r9 = (r3 + (-0.40000000596046448))
			r17 = (r3 + (-0.6600000262260437))
			r18 = (r10 * 0)
			r10 = (r13 > 0.0)
			r19 = (r10 and 1.0 or 0.0)
			r10 = (r8 * 0)
			r8 = fma(0.7307693938884382, r9, 1.25)
			r20 = fma(0.7307693938884382, r9, 1.25)
			r21 = fma(0.7307693938884382, r9, 1.25)
			r9 = fma((-4.7222240618722884), r17, 1.440000057220459)
			r22 = fma((-4.7222240618722884), r17, 1.440000057220459)
			r23 = fma((-4.7222240618722884), r17, 1.440000057220459)
			r17 = (r12 < 0.0)
			r24 = (r17 and 1.0 or 0.0)
			r17 = (r12 > 0.0)
			r12 = (r17 and 1.0 or 0.0)
			r17 = (r13 < 0.0)
			r13 = (r17 and 1.0 or 0.0)
			r17 = (r7 * 0)
			r7 = (r3 >= 0.40000000596046448)
			r25 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r13)
			r13 = (r7 + r19)
			r19 = fma(r18, 2.0, 0)
			r18 = fma(r10, 2.0, 0)
			r10 = (r3 >= 0)
			r7 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r24)
			r24 = (r10 + r12)
			r12 = fma(r17, 2.0, 0)
			r17 = fma(r7, (-1), 1)
			r10 = fma(r7, (-1), 1)
			r26 = fma(r7, (-1), 1)
			r27 = (0.0 - r25)
			r28 = fma(r7, r27, r7)
			r7 = fma(r15, r28, r17)
			r15 = (r3 + (-0.8399999737739563))
			r17 = (r3 >= 0.6600000262260437)
			r27 = (r17 and 1.0 or 0.0)
			r17 = (r3 >= 0.8399999737739563)
			r29 = (r17 and 1.0 or 0.0)
			r17 = fma((-3.1249993015081836), r15, 0.5899999737739563)
			r30 = fma((-3.1249993015081836), r15, 0.5899999737739563)
			r31 = fma((-3.1249993015081836), r15, 0.5899999737739563)
			r15 = fma(r11, r28, r10)
			r11 = fma(r16, r28, r26)
			r26 = A.InitRotateAttr[1]
			r16 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r10 = (0.0 - r27)
			r32 = fma(r25, r10, r25)
			r25 = (r13 * 0)
			r13 = (0.0 - r29)
			r10 = fma(r27, r13, r27)
			r27 = (r24 * 0)
			r24 = (r14 * 0)
			r14 = fma(r8, r32, r7)
			r8 = fma(r20, r32, r15)
			r20 = fma(r21, r32, r11)
			r11 = fma(r9, r10, r14)
			r9 = fma(r22, r10, r8)
			r22 = fma(r23, r10, r20)
			r23 = A.ScaleAttr[2]
			r20 = (r19 * r27)
			r10 = (r12 * r25)
			r8 = (r18 * r24)
			r14 = fma(r20, (-2.0), r19)
			r20 = (r27 * r26)
			r27 = fma(r10, (-2.0), r12)
			r10 = A.ScaleAttr[3]
			r12 = fma(r8, (-2.0), r18)
			r8 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r21 = (r1 + D[2][4])
			r32 = (r25 * r16)
			r25 = fma(r20, (-2.0), r26)
			r20 = (r3 >= 1)
			r3 = (r20 and 1.0 or 0.0)
			r20 = (r21 * r21)
			r26 = (r24 * r28)
			r24 = (0.0 - r3)
			r15 = fma(r29, r24, r29)
			r24 = (r20 * 0)
			r20 = fma(r32, (-2.0), r16)
			r32 = fma(r26, (-2.0), r28)
			r26 = fma(r17, r15, r11)
			r11 = fma(r30, r15, r9)
			r30 = fma(r31, r15, r22)
			r15 = (r24 * 0.5)
			r22 = (r15 * 0)
			r15 = (r24 * 0.5)
			r31 = (r15 * (-1))
			r15 = (r24 * 0.5)
			r24 = (r15 * 0)
			r15 = (r4 + (-0.5))
			r4 = A.ScaleAttr[4]
			r9 = (r2 + (-0.5))
			r2 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r16 = (r5 + (-0.5))
			r5 = fma(r15, 6.2831854820251465, r25)
			r15 = fma(r9, 6.2831854820251465, r32)
			r32 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r25 = A.EmtMat2Attr[3]
			r29 = fma(r16, 6.2831854820251465, r20)
			r16 = A.EmtMat1Attr[1]
			r20 = A.EmtMat1Attr[2]
			r7 = A.EmtMat1Attr[3]
			r13 = fma(r21, r18, r31)
			r18 = fma(r21, r19, r24)
			r24 = fma(r21, r8, r22)
			r21 = A.EmtMat0Attr[1]
			r22 = A.EmtMat0Attr[2]
			r8 = A.EmtMat0Attr[3]
			r19 = fma(r14, r1, r5)
			r5 = fma(r12, r1, r15)
			r15 = fma(r27, r1, r29)
			r29 = fma(r3, 0.090000003576278687, r26)
			r26 = fma(r3, 0.090000003576278687, r11)
			r11 = fma(r3, 0.090000003576278687, r30)
			r30 = fma(r24, r4, r2)
			r2 = fma(r13, r4, r17)
			r17 = fma(r18, r4, r28)
			r28 = (r30 * r16)
			r16 = (r30 * r32)
			r32 = (r26 * r23)
			r23 = (r30 * r21)
			r30 = fma(r2, r20, r28)
			r28 = cos(r5)
			r20 = cos(r19)
			r21 = sin(r15)
			r26 = fma(r2, r9, r16)
			r16 = cos(r15)
			r15 = (r6 * r29)
			r29 = (r11 * r10)
			K[16] = (r32 * D[3][3])
			r32 = sin(r19)
			r19 = sin(r5)
			r5 = fma(r2, r22, r23)
			K[12] = (r15 * D[3][2])
			K[15] = (r29 * D[3][4])
			r29 = (r20 * r16)
			K[21] = (r28 * r20)
			r15 = (r20 * r21)
			r20 = (r32 * r16)
			K[22] = (r28 * r16)
			r16 = fma(r17, r8, r5)
			K[8] = (r28 * r32)
			r5 = (r32 * r21)
			r32 = fma(r17, r25, r26)
			r25 = fma(r17, r7, r30)
			K[10] = (0.0 - r19)
			K[11] = (r16 + D[4][4])
			K[13] = fma(r19, r29, r5)
			K[14] = fma(r19, r5, r29)
			r29 = (0.0 - r15)
			K[20] = fma(r19, r20, r29)
			K[9] = (r28 * r21)
			r28 = (0.0 - r20)
			K[17] = fma(r19, r15, r28)
			K[19] = (r25 + D[5][4])
			r25 = (0.0 - W[17][1])
			r15 = (K[11] + r25)
			r25 = (0.0 - W[17][2])
			r19 = (K[19] + r25)
			r25 = (r15 * r15)
			K[7] = (r32 + D[6][4])
			r32 = fma(r19, r19, r25)
			r19 = (0.0 - W[17][3])
			r25 = (K[7] + r19)
			r19 = fma(r25, r25, r32)
			r25 = sqrt(r19)
			r19 = mn(r25, 2)
			K[18] = (r19 * 0.5)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[16] * r8)
			r8 = (K[12] * r6)
			r6 = (K[15] * r7)
			r7 = (r5 * K[10])
			r9 = (r5 * K[21])
			r10 = (r5 * K[8])
			r5 = fma(r8, K[22], r7)
			r7 = fma(r8, K[13], r9)
			r9 = fma(r8, K[20], r10)
			r8 = fma(K[9], r6, r5)
			r5 = fma(K[17], r6, r7)
			r7 = fma(K[14], r6, r9)
			r9 = (r8 * W[14][1])
			r6 = (r8 * W[13][1])
			r10 = (r8 * W[12][1])
			r8 = fma(r5, W[14][2], r9)
			r9 = fma(r5, W[13][2], r6)
			r6 = fma(r5, W[12][2], r10)
			r5 = fma(r7, W[12][3], r6)
			r6 = fma(r7, W[14][3], r8)
			r8 = fma(r7, W[13][3], r9)
			r7 = (r5 + W[12][4])
			r5 = (r8 + W[13][4])
			r8 = (r6 + W[14][4])
			r6 = fma(r7, K[18], K[11])
			r7 = fma(r5, K[18], K[19])
			r5 = fma(r8, K[18], K[7])
			r8 = (r6 * W[0][1])
			r9 = (r6 * W[1][1])
			r10 = fma(r7, W[0][2], r8)
			r8 = (r6 * W[2][1])
			r11 = fma(r7, W[1][2], r9)
			r9 = fma(r5, W[0][3], r10)
			r10 = fma(r7, W[2][2], r8)
			r8 = fma(r5, W[1][3], r11)
			r11 = (r9 + W[0][4])
			r9 = (r6 * W[3][1])
			r12 = fma(r5, W[2][3], r10)
			r10 = (r8 + W[1][4])
			r8 = (r11 * W[6][1])
			r13 = (r11 * W[7][1])
			r11 = fma(r7, W[3][2], r9)
			r9 = (r12 + W[2][4])
			r12 = fma(r10, W[6][2], r8)
			r8 = fma(r10, W[7][2], r13)
			r10 = fma(r5, W[3][3], r11)
			r11 = (r9 + 0)
			r9 = (r6 * W[11][1])
			r13 = (r6 * W[8][1])
			r14 = (r6 * W[9][1])
			r6 = (r10 + W[3][4])
			r10 = fma(r11, W[7][3], r8)
			r8 = fma(r11, W[6][3], r12)
			r11 = fma(r7, W[11][2], r9)
			r9 = fma(r7, W[8][2], r13)
			r13 = fma(r7, W[9][2], r14)
			r7 = fma(r6, W[7][4], r10)
			r10 = (1.0 / r7)
			r7 = fma(r6, W[6][4], r8)
			r8 = fma(r5, W[11][3], r11)
			r11 = fma(r5, W[8][3], r9)
			r9 = (r7 * r10)
			r7 = (r8 + W[11][4])
			r8 = fma(r5, W[9][3], r13)
			r5 = (r11 + W[8][4])
			r11 = (r8 + W[9][4])
			r8 = (r7 * r9)
			r2 = r5
			r4 = r11
			r1 = r8
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

