-- oink.industries
-- lua source: lua/zarev/vp/za0416/ew0416_bullet__ground.lua
local H = ...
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
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.ScaleAttr[1]
			r13 = (r4 * r4)
			r14 = (r2 * r2)
			r15 = (r5 * r5)
			r16 = fma(r6, r6, r13)
			r13 = fma(r7, r7, r14)
			r14 = fma(r8, r8, r15)
			r15 = fma(r9, r9, r16)
			r16 = A.RandomAttr[1]
			r17 = fma(r10, r10, r13)
			r13 = sqrt(r15)
			r18 = fma(r11, r11, r14)
			r14 = sqrt(r17)
			r19 = sqrt(r18)
			r20 = (r13 > 0.0)
			r21 = (r14 > 0.0)
			r22 = (r19 > 0.0)
			r23 = mn(0.0, r16)
			r24 = r14
			r14 = r19
			r19 = r13
			if r20 then
				r13 = rsq(r15)
				r24 = r13
			end
			r13 = r24
			if r21 then
				r15 = rsq(r17)
				r14 = r15
			end
			r15 = r14
			if r22 then
				r14 = rsq(r18)
				r19 = r14
			end
			r14 = (r23 + (-0.0))
			r23 = clamp(r14, 0.0, 1.0)
			if (not r21) then
				r15 = 0
			end
			K[24] = r15
			r14 = (r23 + r12)
			if r20 then
				r23 = (r24 * r4)
				K[14] = r23
			else
				K[14] = 0
			end
			if r20 then
				r23 = (r24 * r6)
				K[16] = r23
			else
				K[16] = 0
			end
			if r20 then
				r20 = (r24 * r9)
				K[30] = r20
			else
				K[30] = 0
			end
			if r21 then
				r20 = (r15 * r2)
				K[22] = r20
			else
				K[22] = 0
			end
			if r21 then
				r20 = (r15 * r7)
				K[18] = r20
			else
				K[18] = 0
			end
			if r21 then
				r21 = (r15 * r10)
				K[24] = r21
			end
			if r22 then
				r21 = (r19 * r5)
				K[25] = r21
			else
				K[25] = 0
			end
			if r22 then
				r21 = (r19 * r8)
				K[12] = r21
			else
				K[12] = 0
			end
			if r22 then
				r21 = (r19 * r11)
				r13 = r21
			end
			K[23] = r13
			if (not r22) then
				K[23] = 0
			end
			r22 = (1.0 / r3)
			r3 = (r1 * r22)
			r22 = A.RandomAttr[2]
			r13 = A.RandomAttr[3]
			r21 = (r16 * 2.0)
			r19 = floor(r21)
			r21 = (r3 + (-0.15999999642372131))
			r15 = (r13 * 2.0)
			r20 = floor(r15)
			r15 = (r19 > 0.0)
			r24 = (r15 and 1.0 or 0.0)
			r15 = (r22 + r13)
			r23 = (r22 * 2.0)
			r12 = (r19 < 0.0)
			r19 = (r12 and 1.0 or 0.0)
			r12 = floor(r23)
			r23 = (0.0 - r19)
			r19 = (r24 + r23)
			r24 = (r20 > 0.0)
			r23 = (r24 and 1.0 or 0.0)
			r24 = fma(r21, 0.44047619427750712, 1.0700000524520874)
			r18 = fma(r21, (-0.38095237081553668), 0.99000000953674316)
			r17 = fma(r21, 0.44047619427750712, 1.0700000524520874)
			r21 = (r3 + 0)
			r25 = (r12 > 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (r12 < 0.0)
			r12 = (r25 and 1.0 or 0.0)
			r25 = fma(r21, 4.3750003958121031, 0.37000000476837158)
			r27 = (r20 < 0.0)
			r20 = (r27 and 1.0 or 0.0)
			r27 = fma(r21, 1.3125002677552462, 0.77999997138977051)
			r28 = fma(r21, 4.3750003958121031, 0.37000000476837158)
			r21 = (0.0 - r12)
			r12 = (r26 + r21)
			r21 = (r3 >= 0)
			r26 = (r21 and 1.0 or 0.0)
			r21 = (r3 >= 0.15999999642372131)
			r29 = (r21 and 1.0 or 0.0)
			r21 = (r16 + r22)
			r30 = (0.0 - r20)
			r20 = (r23 + r30)
			r30 = (r16 + r13)
			r23 = fma(r26, (-0.37000000476837158), 0.37000000476837158)
			r31 = fma(r26, (-0.77999997138977051), 0.77999997138977051)
			r32 = fma(r26, (-0.37000000476837158), 0.37000000476837158)
			r33 = (0.0 - r29)
			r34 = fma(r26, r33, r26)
			r26 = A.InitRotateAttr[1]
			r33 = A.InitRotateAttr[2]
			r35 = A.InitRotateAttr[3]
			r36 = fma(r21, 0.5, (-0.5))
			r21 = fma(r15, 0.5, (-0.5))
			r15 = fma(r30, 0.5, (-0.5))
			r30 = (r3 >= 1)
			r3 = (r30 and 1.0 or 0.0)
			r30 = (r36 * 0)
			r36 = (r21 * 0)
			r21 = (r12 * 0)
			r12 = (r15 * 0)
			r15 = fma(r30, 2.0, 0)
			r30 = (r19 * 0)
			r19 = (r20 * 0)
			r20 = fma(r36, 2.0, 0)
			r36 = fma(r25, r34, r23)
			r25 = A.ScaleAttr[2]
			r23 = fma(r12, 2.0, 0)
			r12 = fma(r27, r34, r31)
			r31 = (0.0 - r3)
			r27 = fma(r29, r31, r29)
			r31 = fma(r28, r34, r32)
			r34 = (r15 * r21)
			r28 = (r13 + (-0.5))
			r13 = (r19 * r33)
			r32 = (r30 * r35)
			r29 = fma(r24, r27, r36)
			r24 = (r21 * r26)
			r21 = fma(r18, r27, r12)
			r12 = fma(r17, r27, r31)
			r31 = fma(r34, (-2.0), r15)
			r34 = fma(r32, (-2.0), r35)
			r32 = (r23 * r30)
			r30 = fma(r13, (-2.0), r33)
			r13 = (r20 * r19)
			r19 = (r22 + (-0.5))
			r22 = fma(r24, (-2.0), r26)
			r26 = (r16 + (-0.5))
			r16 = fma(r32, (-2.0), r23)
			r32 = fma(r28, 0, r34)
			r28 = A.ScaleAttr[3]
			r34 = fma(r13, (-2.0), r20)
			r13 = fma(r19, 6.2831854820251465, r30)
			r19 = fma(r26, 0, r22)
			r26 = fma(r3, 0.67000001668930054, r21)
			r21 = fma(r16, r1, r32)
			r32 = fma(r3, 1.440000057220459, r12)
			r12 = fma(r34, r1, r13)
			r13 = fma(r31, r1, r19)
			r19 = (r26 * r25)
			r26 = A.ScaleAttr[4]
			r25 = fma(r3, 1.440000057220459, r29)
			r29 = A.LocalVecAttr[1]
			r3 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r34 = sin(r21)
			r16 = (r1 + D[2][4])
			r1 = cos(r21)
			K[15] = (r19 * D[3][3])
			r19 = sin(r12)
			r21 = cos(r12)
			r12 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			K[20] = sin(r13)
			r20 = (r16 * r16)
			r23 = (r14 * r25)
			r14 = cos(r13)
			r13 = (r32 * r28)
			r28 = (r20 * 0)
			K[11] = (r23 * D[3][2])
			r23 = (r19 * r1)
			r20 = (r34 * r21)
			r32 = (r21 * r1)
			r25 = (r34 * r19)
			r24 = (r28 * 0.5)
			r33 = (r24 * 0)
			r24 = (r28 * 0.5)
			r35 = (r24 * (-1))
			r24 = (r28 * 0.5)
			r28 = (r24 * 0)
			r24 = (0.0 - r20)
			K[21] = fma(K[20], r23, r24)
			K[7] = (r13 * D[3][4])
			K[27] = fma(K[20], r25, r32)
			K[8] = (r14 * r1)
			r1 = fma(r16, r29, r33)
			K[26] = fma(K[20], r32, r25)
			K[28] = (r14 * r34)
			K[29] = (r14 * r19)
			r19 = fma(r16, r3, r35)
			r3 = fma(r1, r26, r12)
			r1 = (0.0 - r23)
			K[9] = fma(K[20], r20, r1)
			r20 = fma(r16, r31, r28)
			r31 = fma(r19, r26, r22)
			K[13] = (r14 * r21)
			r14 = (r3 * r4)
			r4 = (r3 * r9)
			r9 = fma(r20, r26, r30)
			r26 = (r3 * r6)
			r3 = fma(r31, r2, r14)
			r14 = fma(r31, r10, r4)
			r4 = fma(r31, r7, r26)
			r26 = fma(r9, r5, r3)
			r3 = fma(r9, r8, r4)
			K[10] = (r26 + D[4][4])
			r26 = fma(r9, r11, r14)
			K[19] = (r3 + D[5][4])
			K[17] = (r26 + D[6][4])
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
			r6 = (K[15] * r5)
			r5 = (K[11] * r8)
			r8 = (r6 * K[21])
			r9 = (K[7] * r7)
			r7 = fma(r5, K[27], r8)
			r8 = (r6 * K[8])
			r10 = (r6 * K[26])
			r11 = fma(r5, K[28], r8)
			r8 = fma(r9, K[29], r7)
			r7 = fma(r5, K[9], r10)
			r10 = (0.0 - r9)
			r12 = fma(K[20], r10, r11)
			r11 = (0.0 + r8)
			r8 = (0.0 * r6)
			r6 = (0.0 + r12)
			r12 = (r11 * K[14])
			r10 = fma(K[13], r9, r7)
			r7 = fma(0.0, r5, r8)
			r8 = fma(r6, K[22], r12)
			r12 = (r11 * K[16])
			r5 = (0.0 + r10)
			r10 = fma(0.0, r9, r7)
			r7 = (r11 * K[30])
			r11 = fma(r6, K[18], r12)
			r12 = fma(r5, K[25], r8)
			r8 = (r10 + 1.0)
			r10 = fma(r6, K[24], r7)
			r7 = fma(r5, K[12], r11)
			r11 = fma(K[10], r8, r12)
			r12 = fma(r5, K[23], r10)
			r5 = fma(K[19], r8, r7)
			r7 = (r11 * W[11][1])
			r10 = (r11 * W[10][1])
			r6 = (r11 * W[9][1])
			r9 = (r11 * W[8][1])
			r11 = fma(K[17], r8, r12)
			r12 = fma(r5, W[11][2], r7)
			r7 = fma(r5, W[10][2], r10)
			r10 = fma(r5, W[9][2], r6)
			r6 = fma(r5, W[8][2], r9)
			r9 = fma(r11, W[11][3], r12)
			r12 = fma(r11, W[10][3], r7)
			r7 = fma(r11, W[9][3], r10)
			r10 = fma(r11, W[8][3], r6)
			r6 = (r9 + W[11][4])
			r9 = (r12 + W[10][4])
			r12 = (r7 + W[9][4])
			r7 = (r10 + W[8][4])
			r3 = r7
			r2 = r12
			r1 = r9
			r4 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

