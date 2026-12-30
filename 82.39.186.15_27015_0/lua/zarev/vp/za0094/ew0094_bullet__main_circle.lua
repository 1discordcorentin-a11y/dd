-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_bullet__main_circle.lua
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
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = A.EmtMat2Attr[4]
			r12 = A.EmtMat1Attr[1]
			r13 = A.EmtMat1Attr[2]
			r14 = A.EmtMat1Attr[3]
			r15 = A.EmtMat1Attr[4]
			r16 = A.EmtMat0Attr[1]
			r17 = A.EmtMat0Attr[2]
			r18 = A.EmtMat0Attr[3]
			r19 = A.EmtMat0Attr[4]
			r20 = A.RandomAttr[2]
			r21 = A.RandomAttr[3]
			r22 = (r4 * 2.0)
			r23 = floor(r22)
			r22 = (r5 * r8)
			r8 = (r5 * r12)
			r12 = fma(r2, r9, r22)
			r22 = (r5 * r16)
			r16 = fma(r2, r13, r8)
			r8 = (r23 < 0.0)
			r13 = (r8 and 1.0 or 0.0)
			r8 = fma(r7, r10, r12)
			r12 = fma(r2, r17, r22)
			r2 = fma(r7, r14, r16)
			r16 = (r4 + r20)
			r14 = (r20 + r21)
			r17 = (r4 + r21)
			r22 = fma(r7, r18, r12)
			r7 = fma(r16, 0.5, (-0.5))
			r16 = fma(r14, 0.5, (-0.5))
			r14 = fma(r17, 0.5, (-0.5))
			K[30] = (r8 + r11)
			K[9] = (r22 + r19)
			r19 = A.ScaleAttr[3]
			r22 = (r23 > 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (r3 + 0)
			r11 = (r3 + (-0.2199999988079071))
			r8 = (0.0 - r13)
			r13 = (r8 + r23)
			r8 = (r3 + (-0.41999998688697815))
			r23 = (r3 + (-0.69999998807907104))
			r17 = (r20 * 2.0)
			r18 = fma(5.5909092079016789, r22, 0)
			r12 = floor(r17)
			r17 = fma(5.5909092079016789, r22, 0)
			r10 = fma(5.5909092079016789, r22, 0)
			r22 = fma(1.2000001192092966, r11, 1.2300000190734863)
			r5 = fma(1.2000001192092966, r11, 1.2300000190734863)
			r9 = fma(1.2000001192092966, r11, 1.2300000190734863)
			r11 = fma(r8, 0.78571438454851761, 1.4700000286102295)
			r24 = fma(r8, 0.78571438454851761, 1.4700000286102295)
			r25 = fma(r8, 0.78571438454851761, 1.4700000286102295)
			r8 = fma(r23, 0.59999980131785868, 1.690000057220459)
			r26 = fma(r23, 0.59999980131785868, 1.690000057220459)
			r27 = fma(r23, 0.59999980131785868, 1.690000057220459)
			r23 = (r21 * 2.0)
			r28 = floor(r23)
			r23 = (r3 >= 0)
			r29 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.2199999988079071)
			r30 = (r23 and 1.0 or 0.0)
			K[25] = (r2 + r15)
			r2 = fma(r29, 0, 0)
			r15 = fma(r29, 0, 0)
			r23 = fma(r29, 0, 0)
			r31 = (r14 * 0)
			r14 = (r12 < 0.0)
			r32 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r29)
			r33 = fma(r30, r14, r29)
			r14 = (r12 > 0.0)
			r12 = (r14 and 1.0 or 0.0)
			r14 = (r13 * 0)
			r13 = (r28 < 0.0)
			r29 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - K[9])
			r34 = (r13 + W[17][1])
			r13 = (r28 > 0.0)
			r28 = (r13 and 1.0 or 0.0)
			r13 = fma(r18, r33, r23)
			r18 = (0.0 - r32)
			r32 = (r18 + r12)
			r18 = (r7 * 0)
			r7 = A.InitRotateAttr[1]
			r12 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r35 = (r16 * 0)
			r16 = (r3 >= 0.41999998688697815)
			r36 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r29)
			r29 = (r16 + r28)
			r16 = (r3 >= 0.69999998807907104)
			r28 = (r16 and 1.0 or 0.0)
			r16 = (r32 * 0)
			r32 = fma(r17, r33, r2)
			r2 = fma(r35, 2.0, 0)
			r35 = (0.0 - r36)
			r17 = fma(r30, r35, r30)
			r30 = fma(r18, 2.0, 0)
			r18 = (0.0 - r28)
			r35 = fma(r36, r18, r36)
			r18 = (r29 * 0)
			r29 = fma(r10, r33, r15)
			r33 = fma(r31, 2.0, 0)
			r31 = fma(r22, r17, r13)
			r13 = fma(r5, r17, r32)
			r32 = A.ScaleAttr[2]
			r5 = (r2 * r18)
			r22 = fma(r9, r17, r29)
			r29 = fma(r11, r35, r31)
			r31 = (r30 * r16)
			r11 = fma(r24, r35, r13)
			r13 = (r16 * r7)
			r16 = fma(r5, (-2.0), r2)
			r2 = (0.0 - K[25])
			r5 = (r2 + W[17][2])
			r2 = (0.0 - K[30])
			r24 = (r2 + W[17][3])
			r2 = fma(r31, (-2.0), r30)
			r30 = (r34 * r34)
			r31 = fma(r13, (-2.0), r7)
			r7 = (r3 >= 1)
			r3 = (r7 and 1.0 or 0.0)
			r7 = (r18 * r12)
			r18 = fma(r25, r35, r22)
			r35 = (r33 * r14)
			r22 = fma(r5, r5, r30)
			r30 = (r14 * r23)
			r14 = (0.0 - r3)
			r25 = fma(r28, r14, r28)
			r14 = fma(r7, (-2.0), r12)
			r12 = (r20 + (-0.5))
			r20 = (r21 + (-0.5))
			r21 = fma(r24, r24, r22)
			r22 = fma(r30, (-2.0), r23)
			r30 = rsq(r21)
			r23 = fma(r8, r25, r29)
			r29 = sqrt(r21)
			r21 = fma(r26, r25, r11)
			r11 = fma(r27, r25, r18)
			r25 = fma(r12, 6.2831854820251465, r14)
			r14 = (r4 + (-0.5))
			r4 = fma(r3, 1.8700000047683716, r23)
			r23 = fma(r3, 1.8700000047683716, r21)
			r21 = fma(r3, 1.8700000047683716, r11)
			r11 = fma(r35, (-2.0), r33)
			r33 = fma(r20, 0, r22)
			K[19] = (r24 * r30)
			r24 = fma(r14, 0, r31)
			r31 = (r6 * r4)
			K[24] = (r34 * r30)
			K[16] = (r5 * r30)
			r30 = fma(r11, r1, r33)
			r11 = (0.0 - W[1][2])
			r33 = (K[19] * r11)
			r11 = fma(r16, r1, r25)
			r25 = fma(r2, r1, r24)
			K[23] = (r31 * D[3][2])
			r31 = (0.0 - W[1][3])
			r24 = (K[24] * r31)
			r31 = (r23 * r32)
			r32 = (0.0 - W[1][3])
			r23 = (0.0 - r33)
			r33 = fma(K[16], r32, r23)
			r32 = (0.0 - W[1][1])
			r23 = (K[16] * r32)
			r32 = (r21 * r19)
			r21 = (0.0 - W[1][1])
			r19 = (0.0 - r24)
			r24 = fma(K[19], r21, r19)
			r21 = cos(r30)
			r19 = (r33 * r33)
			r1 = sin(r30)
			r30 = cos(r25)
			r2 = sin(r25)
			r25 = (0.0 - W[1][2])
			r16 = (0.0 - r23)
			r23 = fma(K[24], r25, r16)
			r16 = sin(r11)
			r25 = fma(r24, r24, r19)
			r19 = cos(r11)
			K[31] = (r31 * D[3][3])
			K[14] = (r32 * D[3][4])
			r32 = mn(r29, 2)
			r29 = fma(r23, r23, r25)
			r25 = rsq(r29)
			K[22] = (r21 * r30)
			r29 = (r30 * r16)
			r31 = (r30 * r19)
			K[8] = (r21 * r2)
			r30 = (r2 * r19)
			r11 = (r2 * r16)
			K[7] = (r21 * r19)
			K[29] = (0.0 - r1)
			K[27] = (r21 * r16)
			K[12] = fma(r1, r31, r11)
			r16 = (0.0 - r29)
			K[13] = fma(r1, r30, r16)
			K[10] = (r24 * r25)
			r24 = (0.0 - r30)
			K[11] = fma(r1, r29, r24)
			K[18] = (r23 * r25)
			K[15] = (r33 * r25)
			r25 = (K[19] * K[10])
			K[17] = fma(r1, r11, r31)
			r11 = (K[24] * K[18])
			r1 = (0.0 - r25)
			K[20] = fma(K[16], K[18], r1)
			r1 = (0.0 - r11)
			K[21] = fma(K[19], K[15], r1)
			r1 = (K[16] * K[15])
			r11 = (0.0 - r1)
			K[28] = fma(K[24], K[10], r11)
			K[26] = (r32 * 0.5)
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-1.5), r6)
			r6 = (K[23] * r8)
			r8 = (K[31] * r5)
			r5 = (K[14] * r7)
			r7 = (r8 * K[29])
			r9 = (r8 * K[22])
			r10 = (r8 * K[8])
			r8 = fma(r6, K[7], r7)
			r7 = fma(r6, K[12], r9)
			r9 = fma(r6, K[13], r10)
			r6 = fma(K[27], r5, r8)
			r8 = fma(K[11], r5, r7)
			r7 = (K[15] * r6)
			r10 = fma(K[17], r5, r9)
			r9 = (K[10] * r6)
			r5 = (K[18] * r6)
			r6 = fma(K[20], r8, r7)
			r7 = fma(K[21], r8, r9)
			r9 = fma(K[24], r10, r6)
			r6 = fma(K[28], r8, r5)
			r5 = fma(K[16], r10, r7)
			r7 = (0.0 + r9)
			r9 = fma(K[19], r10, r6)
			r6 = (0.0 + r5)
			r5 = fma(r7, K[26], K[9])
			r7 = (0.0 + r9)
			r9 = fma(r6, K[26], K[25])
			r6 = (r5 * W[11][1])
			r10 = (r5 * W[10][1])
			r8 = (r5 * W[9][1])
			r11 = (r5 * W[8][1])
			r5 = fma(r7, K[26], K[30])
			r7 = fma(r9, W[11][2], r6)
			r6 = fma(r9, W[10][2], r10)
			r10 = fma(r9, W[9][2], r8)
			r8 = fma(r9, W[8][2], r11)
			r9 = fma(r5, W[11][3], r7)
			r7 = fma(r5, W[10][3], r6)
			r6 = fma(r5, W[9][3], r10)
			r10 = fma(r5, W[8][3], r8)
			r5 = (r9 + W[11][4])
			r9 = (r7 + W[10][4])
			r7 = (r6 + W[9][4])
			r6 = (r10 + W[8][4])
			r2 = r6
			r3 = r7
			r1 = r9
			r4 = r5
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

