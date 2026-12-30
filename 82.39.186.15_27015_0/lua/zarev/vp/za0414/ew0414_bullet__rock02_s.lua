-- oink.industries
-- lua source: lua/zarev/vp/za0414/ew0414_bullet__rock02_s.lua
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
			r12 = A.RandomAttr[1]
			r13 = (r2 * r2)
			r14 = (r4 * r4)
			r15 = (r5 * r5)
			r16 = fma(r7, r7, r13)
			r13 = fma(r6, r6, r14)
			r14 = fma(r8, r8, r15)
			r15 = fma(r10, r10, r16)
			r16 = fma(r9, r9, r13)
			r13 = sqrt(r15)
			r17 = fma(r11, r11, r14)
			r14 = sqrt(r16)
			r18 = mn(0.0, r12)
			r19 = sqrt(r17)
			r20 = (r18 + (-0.0))
			r18 = clamp(r20, 0.0, 1.0)
			r20 = (r13 > 0.0)
			r13 = (r14 > 0.0)
			r14 = A.ScaleAttr[1]
			r21 = (r19 > 0.0)
			r22 = r16
			r23 = r17
			r24 = r19
			r19 = r14
			if r20 then
				r25 = rsq(r15)
				r15 = r25
			else
				r15 = 0
			end
			r25 = r15
			if (not r20) then
				r25 = 0
			end
			K[33] = r25
			if r13 then
				r15 = rsq(r16)
				r22 = r15
			end
			if r21 then
				r15 = rsq(r17)
				r17 = r15
			else
				r17 = 0
			end
			if (not r21) then
				r23 = 0
			end
			K[10] = r23
			if (not r21) then
				r24 = 0
			end
			r23 = (r18 + r14)
			K[28] = r24
			if r20 then
				r24 = (r25 * r2)
				K[32] = r24
			else
				K[32] = 0
			end
			if r20 then
				r24 = (r25 * r7)
				K[26] = r24
			else
				K[26] = 0
			end
			if r13 then
				r24 = (r22 * r4)
				K[22] = r24
			else
				K[22] = 0
			end
			if r13 then
				r24 = (r22 * r6)
				K[34] = r24
			else
				K[34] = 0
			end
			if r13 then
				r13 = (r22 * r9)
				K[29] = r13
			else
				K[29] = 0
			end
			if r20 then
				r20 = (r25 * r10)
				K[33] = r20
			end
			if r21 then
				r20 = (r17 * r5)
				r19 = r20
			end
			K[13] = r19
			if r21 then
				r19 = (r17 * r8)
				K[28] = r19
			end
			if r21 then
				r19 = (r17 * r11)
				K[10] = r19
			end
			if (not r21) then
				K[13] = 0
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r17 = (r12 + r21)
			r20 = (r21 + r19)
			r25 = (r12 + r19)
			r13 = fma(r17, 0.5, (-0.5))
			r17 = fma(r20, 0.5, (-0.5))
			r20 = fma(r25, 0.5, (-0.5))
			r25 = (r12 * 2.0)
			r22 = floor(r25)
			r25 = (r22 > 0.0)
			r24 = (r25 and 1.0 or 0.0)
			r25 = (r22 < 0.0)
			r22 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r22)
			r22 = (r24 + r25)
			r24 = (r21 * 2.0)
			r25 = (r19 * 2.0)
			r14 = floor(r24)
			r24 = floor(r25)
			r25 = (r13 * 0.01745329238474369)
			r13 = (r20 * 0.01745329238474369)
			r20 = (r3 + (-0.50999999046325684))
			r18 = (r14 > 0.0)
			r15 = (r18 and 1.0 or 0.0)
			r18 = (r14 < 0.0)
			r14 = (r18 and 1.0 or 0.0)
			r18 = (r3 + (-0.81999999284744263))
			r16 = (r24 > 0.0)
			r26 = (r16 and 1.0 or 0.0)
			r16 = fma(r20, (-0.83870964020521688), 1)
			r27 = (r24 < 0.0)
			r24 = (r27 and 1.0 or 0.0)
			r27 = fma(r20, (-0.83870964020521688), 1)
			r28 = fma(r20, (-0.83870964020521688), 1)
			r20 = fma(r18, (-4.1111110007321434), 0.74000000953674316)
			r29 = fma(r18, (-4.1111110007321434), 0.74000000953674316)
			r30 = fma(r18, (-4.1111110007321434), 0.74000000953674316)
			r18 = (0.0 - r14)
			r14 = (r15 + r18)
			r18 = (0.0 - r24)
			r24 = (r26 + r18)
			r18 = (r17 * 0.01745329238474369)
			r17 = fma(r25, 2.0, 0.087266460061073303)
			r25 = fma(r18, 2.0, 0.087266460061073303)
			r18 = fma(r13, 2.0, 0.087266460061073303)
			r13 = (r3 >= 0)
			r26 = (r13 and 1.0 or 0.0)
			r13 = (r3 + 0)
			r15 = (r3 >= 0.50999999046325684)
			r31 = (r15 and 1.0 or 0.0)
			r15 = fma(r26, (-1), 1)
			r32 = fma(r26, (-1), 1)
			r33 = fma(r26, (-1), 1)
			r34 = fma(r13, 0, 1)
			r35 = (0.0 - r31)
			r36 = fma(r26, r35, r26)
			r26 = fma(r13, 0, 1)
			r35 = fma(r13, 0, 1)
			r13 = fma(r34, r36, r32)
			r32 = fma(r26, r36, r15)
			r15 = (r1 * (-0.014499555797527194))
			r26 = fma(r35, r36, r33)
			r36 = exp2(r15)
			r15 = (r3 >= 1)
			r35 = (r15 and 1.0 or 0.0)
			r15 = (r3 >= 0.81999999284744263)
			r3 = (r15 and 1.0 or 0.0)
			r15 = fma(r36, (-100.00009536752259), 100.00009536752259)
			r36 = (r14 * 1)
			r14 = (r24 * 1)
			r24 = (0.0 - r3)
			r33 = fma(r31, r24, r31)
			r24 = (r22 * 1)
			r22 = (0.0 - r35)
			r31 = fma(r3, r22, r3)
			r3 = fma(r16, r33, r13)
			r16 = fma(r27, r33, r32)
			r32 = fma(r28, r33, r26)
			r33 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r27 = fma(r20, r31, r3)
			r3 = fma(r29, r31, r16)
			r29 = fma(r30, r31, r32)
			r30 = (r17 * r36)
			r32 = (r36 * r33)
			r36 = (r1 + D[2][4])
			r1 = (r25 * r14)
			r31 = (r14 * r26)
			r14 = fma(r1, (-2.0), r25)
			r1 = fma(r30, (-2.0), r17)
			r17 = (r24 * r28)
			r30 = (r18 * r24)
			r24 = fma(r31, (-2.0), r26)
			r31 = fma(r30, (-2.0), r18)
			r18 = fma(r32, (-2.0), r33)
			r33 = fma(r17, (-2.0), r28)
			r28 = (r36 * (-0.043943305035189187))
			r17 = exp2(r28)
			r28 = fma(r17, (-32.830826421560914), 32.830826421560914)
			r17 = (0.0 - r28)
			r28 = (r36 + r17)
			r17 = (r28 * 33.33336512250753)
			r28 = (r17 * 0.0040000001899898052)
			r17 = (r28 * 0)
			r32 = (r28 * (-1))
			r30 = (r28 * 0)
			r28 = (r36 * (-0.043943305035189187))
			r36 = exp2(r28)
			r28 = fma(r36, (-33.33336512250753), 33.33336512250753)
			r36 = A.ScaleAttr[2]
			r26 = (r19 + (-0.5))
			r19 = A.ScaleAttr[4]
			r25 = (r12 + (-0.5))
			r12 = (r32 * K[28])
			r16 = (r32 * K[26])
			r20 = (r21 + (-0.5))
			r21 = fma(r26, 6.2831854820251465, r33)
			r26 = fma(r25, 6.2831854820251465, r18)
			r18 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r33 = A.LocalVecAttr[3]
			r13 = (r32 * K[34])
			r32 = fma(r17, K[13], r12)
			r12 = fma(r17, K[32], r16)
			r16 = fma(r17, K[22], r13)
			r17 = fma(r20, 6.2831854820251465, r24)
			r20 = fma(r30, K[33], r12)
			r12 = fma(r30, K[10], r32)
			r32 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r22 = fma(r1, r15, r26)
			r26 = fma(r30, K[29], r16)
			r30 = fma(r14, r15, r17)
			r14 = fma(r35, 0, r27)
			r27 = fma(r28, r18, r26)
			r18 = fma(r28, r25, r20)
			r20 = fma(r28, r33, r12)
			r28 = fma(r31, r15, r21)
			r15 = fma(r35, 0, r3)
			r3 = cos(r30)
			r21 = fma(r27, r19, r32)
			r32 = fma(r18, r19, r24)
			r18 = fma(r20, r19, r13)
			r13 = sin(r30)
			r30 = cos(r22)
			r19 = (r23 * r14)
			r23 = sin(r22)
			r22 = fma(r35, 0, r29)
			r29 = A.ScaleAttr[3]
			r35 = (r15 * r36)
			r36 = cos(r28)
			K[25] = (r19 * D[3][2])
			r19 = sin(r28)
			r28 = (r21 * r6)
			r6 = (r21 * r4)
			K[21] = (r35 * D[3][3])
			r35 = (r30 * r3)
			r4 = (r23 * r13)
			r15 = (r30 * r13)
			r14 = (r21 * r9)
			K[30] = (r36 * r30)
			K[17] = (r36 * r23)
			K[14] = fma(r19, r35, r4)
			r30 = fma(r32, r7, r28)
			K[15] = fma(r19, r4, r35)
			r4 = (r23 * r3)
			r23 = fma(r32, r2, r6)
			r6 = A.EmtMat0Attr[4]
			K[12] = (r36 * r3)
			r3 = (r22 * r29)
			r29 = fma(r32, r10, r14)
			r32 = (0.0 - r15)
			K[11] = fma(r19, r4, r32)
			K[8] = (0.0 - r19)
			r32 = (0.0 - r4)
			K[9] = fma(r19, r15, r32)
			r19 = A.EmtMat1Attr[4]
			r15 = A.EmtMat2Attr[4]
			K[16] = (r3 * D[3][4])
			K[7] = (r36 * r13)
			r36 = fma(r18, r8, r30)
			r30 = fma(r18, r5, r23)
			K[19] = (r30 + r6)
			r30 = fma(r18, r11, r29)
			K[24] = (r36 + r19)
			r36 = (0.0 - W[17][1])
			r19 = (K[19] + r36)
			K[18] = (r30 + r15)
			r15 = (0.0 - W[17][2])
			r30 = (K[24] + r15)
			r15 = (r19 * r19)
			r19 = fma(r30, r30, r15)
			r30 = (0.0 - W[17][3])
			r15 = (K[18] + r30)
			r30 = fma(r15, r15, r19)
			r19 = sqrt(r30)
			r30 = mn(r19, 3)
			K[31] = (r30 * 0.33333333333333331)
			K[23] = (0.0 - K[19])
			K[20] = (0.0 - K[24])
			K[27] = (0.0 - K[18])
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[25] * r6)
			r6 = (K[21] * r8)
			r8 = (r6 * K[17])
			r9 = (r6 * K[8])
			r10 = (r6 * K[30])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[12], r9)
			r9 = (K[16] * r7)
			r7 = fma(0.0, r5, r11)
			r11 = fma(r5, K[11], r8)
			r8 = fma(r5, K[14], r10)
			r5 = fma(K[7], r9, r6)
			r6 = fma(0.0, r9, r7)
			r7 = fma(K[9], r9, r8)
			r8 = fma(K[15], r9, r11)
			r11 = (0.0 + r5)
			r5 = (r11 * K[34])
			r9 = (0.0 + r7)
			r7 = (r11 * K[22])
			r10 = (r11 * K[29])
			r11 = fma(r9, K[26], r5)
			r5 = (0.0 + r8)
			r8 = fma(r9, K[32], r7)
			r7 = fma(r9, K[33], r10)
			r9 = fma(r5, K[28], r11)
			r11 = fma(r5, K[13], r8)
			r8 = (r6 + 1.0)
			r6 = fma(r5, K[10], r7)
			r5 = fma(K[19], r8, r11)
			r11 = fma(K[18], r8, r6)
			r6 = fma(K[24], r8, r9)
			r8 = (K[23] + r5)
			r5 = (K[20] + r6)
			r6 = (K[27] + r11)
			r11 = fma(K[31], r8, K[19])
			r8 = fma(K[31], r5, K[24])
			r5 = fma(K[31], r6, K[18])
			r6 = (r11 * W[0][1])
			r9 = (r11 * W[1][1])
			r7 = (r11 * W[2][1])
			r10 = fma(r8, W[0][2], r6)
			r6 = fma(r8, W[1][2], r9)
			r9 = fma(r8, W[2][2], r7)
			r7 = fma(r5, W[0][3], r10)
			r10 = (r11 * W[3][1])
			r12 = fma(r5, W[1][3], r6)
			r6 = fma(r5, W[2][3], r9)
			r9 = (r7 + W[0][4])
			r7 = fma(r8, W[3][2], r10)
			r10 = (r12 + W[1][4])
			r12 = (r6 + W[2][4])
			r6 = (r9 * W[7][1])
			r13 = fma(r5, W[3][3], r7)
			r7 = (r12 + 0)
			r12 = fma(r10, W[7][2], r6)
			r6 = (r9 * W[6][1])
			r9 = (r13 + W[3][4])
			r13 = fma(r7, W[7][3], r12)
			r12 = (r11 * W[9][1])
			r14 = fma(r10, W[6][2], r6)
			r10 = (r11 * W[11][1])
			r6 = fma(r9, W[7][4], r13)
			r13 = (1.0 / r6)
			r6 = fma(r8, W[9][2], r12)
			r12 = fma(r7, W[6][3], r14)
			r7 = (r11 * W[8][1])
			r11 = fma(r8, W[11][2], r10)
			r10 = fma(r5, W[9][3], r6)
			r6 = fma(r8, W[8][2], r7)
			r8 = fma(r9, W[6][4], r12)
			r12 = fma(r5, W[11][3], r11)
			r11 = (r10 + W[9][4])
			r4 = r11
			r11 = fma(r5, W[8][3], r6)
			r5 = (r8 * r13)
			r13 = (r12 + W[11][4])
			r3 = r13
			r12 = (r11 + W[8][4])
			r11 = (r5 * r13)
			r2 = r12
			r1 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

