-- oink.industries
-- lua source: lua/zarev/vp/za0444/ew0444_stone__ishi_ground_copy1_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46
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
			r4 = A.RandomAttr[3]
			r5 = (r1 + 0)
			r6 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.EmtMat0Attr[4]
			r13 = A.EmtMat1Attr[1]
			r14 = A.EmtMat1Attr[2]
			r15 = A.EmtMat1Attr[3]
			r16 = (r2 * 2.0)
			r17 = floor(r16)
			r16 = A.EmtMat0Attr[1]
			r18 = A.EmtMat0Attr[2]
			r19 = A.EmtMat0Attr[3]
			r20 = A.ScaleAttr[1]
			r21 = A.ScaleAttr[2]
			r22 = A.ScaleAttr[3]
			r23 = mn(0.0, r2)
			r24 = (r13 * r6)
			r25 = (r23 + (-0.0))
			r23 = clamp(r25, 0.0, 1.0)
			r25 = (r9 * r6)
			r26 = (r16 * r6)
			r6 = fma(r14, r7, r24)
			r24 = (r23 + r20)
			r23 = (r3 * 2.0)
			r20 = (r2 * 1)
			r27 = floor(r23)
			r23 = fma(r18, r7, r26)
			r26 = fma(r15, r8, r6)
			r6 = (r2 + r3)
			r28 = fma(r5, 0.25, r20)
			r20 = fma(r10, r7, r25)
			r25 = floor(r28)
			r7 = (r21 * 1)
			r21 = (r22 * 1)
			r22 = (r3 + r4)
			r5 = (r4 * 2.0)
			r29 = fma(r19, r8, r23)
			r23 = floor(r5)
			r5 = (r2 + r4)
			r30 = fma(r11, r8, r20)
			r20 = A.EmtMat2Attr[4]
			r8 = (r27 < 0.0)
			r31 = (r8 and 1.0 or 0.0)
			r8 = fma(r22, 0.5, (-0.5))
			r22 = (r27 > 0.0)
			r27 = (r22 and 1.0 or 0.0)
			r22 = fma(r6, 0.5, (-0.5))
			r6 = fma(r5, 0.5, (-0.5))
			r5 = (r17 < 0.0)
			r32 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r31)
			r31 = (r5 + r27)
			r27 = (r17 > 0.0)
			r17 = (r27 and 1.0 or 0.0)
			r27 = (r8 * 0)
			r8 = (r22 * 0)
			r22 = A.EmtMat1Attr[4]
			r5 = (r6 * 0)
			r6 = (r23 < 0.0)
			r33 = (r6 and 1.0 or 0.0)
			r6 = (r19 * r19)
			r34 = (r23 > 0.0)
			r23 = (r34 and 1.0 or 0.0)
			r34 = (0.0 - r32)
			r32 = (r34 + r17)
			r34 = fma(r27, 2.0, 0)
			r27 = (r16 * r16)
			r17 = fma(r8, 2.0, 0)
			r8 = fma(r5, 2.0, 0)
			r5 = (r18 * r18)
			r35 = (0.0 - r33)
			r33 = (r35 + r23)
			r35 = (r1 * (-0.15200313166341733))
			r1 = r9
			r23 = r10
			r36 = r8
			r37 = r11
			r38 = fma(r13, r13, r27)
			r27 = fma(r14, r14, r5)
			K[34] = (r30 + r20)
			r20 = fma(r15, r15, r6)
			r6 = (0.0 - r25)
			r25 = (r28 + r6)
			r6 = exp2(r35)
			r35 = (r28 * 6.28318548)
			r28 = fma(r9, r9, r38)
			r38 = fma(r10, r10, r27)
			r27 = sqrt(r28)
			r30 = fma(r11, r11, r20)
			r20 = sqrt(r38)
			K[28] = (r29 + r12)
			r29 = sqrt(r30)
			K[26] = (r26 + r22)
			r22 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r12 = A.InitRotateAttr[3]
			r5 = r28
			r39 = r38
			r40 = r30
			r41 = r26
			r42 = r22
			r43 = r12
			r44 = cos(r35)
			r35 = fma(r6, (-9.9999976158147774), 9.9999976158147774)
			r6 = (r33 * 1)
			r33 = (r25 >= 0.5)
			r45 = (r33 and 1.0 or 0.0)
			r33 = (r31 * 1)
			r31 = (r27 > 0.0)
			r27 = (r32 * 1)
			r32 = (r20 > 0.0)
			r20 = fma(r25, (-0.019999999552965164), 1.0)
			r25 = (r29 > 0.0)
			if r31 then
				r29 = rsq(r28)
				r5 = r29
			end
			r29 = r5
			if r32 then
				r28 = rsq(r38)
				r39 = r28
			end
			r28 = fma(r44, 0.5, 0.5)
			if r25 then
				r44 = rsq(r30)
				r40 = r44
			end
			r44 = fma(r45, (-0.019999999552965164), 0.019999999552965164)
			r45 = (r34 * r6)
			r30 = (r17 * r33)
			r38 = (r6 * r26)
			r6 = (r33 * r22)
			r33 = (r8 * r27)
			r46 = (r27 * r12)
			r27 = fma(r28, (-0.019999999552965164), 1.0)
			r28 = fma(r30, (-2.0), r17)
			r17 = fma(r38, (-2.0), r26)
			r38 = fma(r45, (-2.0), r34)
			r45 = r40
			if r31 then
				r34 = (r5 * r13)
				r41 = r34
			end
			r34 = fma(r6, (-2.0), r22)
			r6 = (r3 + (-0.5))
			r3 = fma(r46, (-2.0), r12)
			K[11] = r41
			if r31 then
				r41 = (r5 * r16)
				r42 = r41
			end
			K[17] = r42
			if r31 then
				r42 = (r5 * r9)
				r1 = r42
			end
			r42 = fma(r33, (-2.0), r8)
			K[36] = r1
			if r32 then
				r1 = (r39 * r14)
				r43 = r1
			end
			K[24] = r43
			if r32 then
				r43 = (r39 * r10)
				r23 = r43
			end
			K[32] = r23
			if r32 then
				r23 = (r39 * r18)
				r29 = r23
			end
			K[21] = r29
			if r25 then
				r29 = (r40 * r15)
				r36 = r29
			end
			r29 = (r27 * 0)
			r27 = abs(r20)
			r20 = (r27 + (-0.0))
			r27 = (0.0 - r44)
			r44 = (r27 + 1.0)
			r27 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = fma(r6, 6.2831854820251465, r17)
			r17 = (0.0 - W[17][1])
			r6 = (K[28] + r17)
			r17 = fma(1, r20, r29)
			r20 = abs(r44)
			r44 = (r20 + (-0.0))
			r20 = fma(r27, 1.0471975803375244, r3)
			r27 = fma(r4, 1.0471975803375244, r34)
			r4 = (0.0 - W[17][2])
			r34 = (K[26] + r4)
			r4 = (r6 * r6)
			r6 = (r24 * 1)
			r24 = fma(0, r44, r17)
			r44 = fma(r42, r35, r20)
			r42 = fma(r28, r35, r27)
			r27 = fma(r38, r35, r2)
			r38 = fma(r34, r34, r4)
			r4 = (0.0 - W[17][3])
			r34 = (K[34] + r4)
			K[15] = r36
			if r25 then
				r36 = (r40 * r11)
				r37 = r36
			end
			r36 = (r24 * r6)
			K[29] = r37
			if r25 then
				r37 = (r40 * r19)
				r45 = r37
			end
			r37 = (K[28] * W[10][1])
			r40 = (r24 * r7)
			r7 = fma(r34, r34, r38)
			r34 = cos(r44)
			K[20] = (r36 * D[3][2])
			r36 = sin(r44)
			r44 = sin(r42)
			r38 = fma(K[26], W[10][2], r37)
			r37 = cos(r42)
			K[31] = (r40 * D[3][3])
			r40 = cos(r27)
			r42 = (r24 * r21)
			r24 = sin(r27)
			r27 = (K[28] * W[11][1])
			K[25] = r45
			if (not r31) then
				K[17] = 0
			end
			r45 = fma(K[34], W[10][3], r38)
			K[7] = (r42 * D[3][4])
			r42 = fma(K[26], W[11][2], r27)
			if (not r31) then
				K[11] = 0
			end
			if (not r32) then
				K[21] = 0
			end
			K[33] = (r34 * r44)
			if (not r31) then
				K[36] = 0
			end
			r31 = (r44 * r40)
			K[12] = (r34 * r40)
			r27 = (r37 * r40)
			r40 = (r37 * r24)
			r38 = (r44 * r24)
			K[8] = (r34 * r24)
			K[9] = (r34 * r37)
			r34 = (r45 + W[10][4])
			K[23] = (0.0 - r36)
			r45 = (0.0 - r40)
			K[19] = fma(r36, r31, r45)
			r45 = (0.0 - r31)
			K[35] = fma(r36, r40, r45)
			K[30] = fma(r36, r27, r38)
			K[27] = fma(r36, r38, r27)
			r36 = fma(K[34], W[11][3], r42)
			if (not r32) then
				K[24] = 0
			end
			r42 = (r36 + W[11][4])
			if (not r25) then
				K[25] = 0
			end
			r36 = fma(0.0, r42, r34)
			r27 = fma(0.0, r34, r42)
			r42 = sqrt(r7)
			r7 = (1.0 / r27)
			if (not r32) then
				K[32] = 0
			end
			if (not r25) then
				K[15] = 0
			end
			if (not r25) then
				K[29] = 0
			end
			r25 = (r36 * 0.05000000074505806)
			r32 = mn(r42, 1)
			r42 = (0.0 - r7)
			r27 = fma(r25, r42, 0.05000000074505806)
			K[16] = (r32 * 1)
			K[13] = (0.0 - K[28])
			r32 = (0.0 - r27)
			r27 = (r36 + r32)
			K[18] = (0.0 - K[26])
			K[22] = (0.0 - K[34])
			r36 = (r7 * r27)
			r27 = (0.0 - W[18][2])
			r7 = fma(r36, W[18][4], r27)
			r36 = (1.0 / r7)
			r7 = (0.0 - W[18][3])
			r27 = fma(r36, r7, (-0.5))
			r7 = (r27 * 2)
			r27 = clamp(r7, 0.0, 1.0)
			K[10] = (r27 <= 0.0)
			if (not K[10]) then
			else
				K[14] = (W[18][2] * 5.0)
			end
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
			r6 = (K[20] * r8)
			r8 = (K[31] * r5)
			r5 = (r8 * K[23])
			r9 = (K[7] * r7)
			r7 = (r8 * K[9])
			r10 = (r8 * K[33])
			r11 = (0.0 * r8)
			r8 = fma(r6, K[12], r5)
			r5 = fma(r6, K[30], r7)
			r7 = fma(r6, K[19], r10)
			r10 = fma(0.0, r6, r11)
			r11 = fma(K[8], r9, r8)
			r8 = fma(K[35], r9, r5)
			r5 = fma(K[27], r9, r7)
			r7 = fma(0.0, r9, r10)
			r9 = (0.0 + r11)
			r11 = (0.0 + r8)
			r8 = (0.0 + r5)
			r5 = (r9 * K[17])
			r10 = (r9 * K[11])
			r6 = (r9 * K[36])
			r9 = fma(r11, K[21], r5)
			r5 = (r7 + 1.0)
			r7 = fma(r11, K[24], r10)
			r10 = fma(r11, K[32], r6)
			r6 = fma(r8, K[25], r9)
			r9 = fma(r8, K[15], r7)
			r7 = fma(r8, K[29], r10)
			r8 = fma(K[28], r5, r6)
			r6 = fma(K[26], r5, r9)
			r9 = fma(K[34], r5, r7)
			r5 = (K[13] + r8)
			r8 = (K[18] + r6)
			r6 = (K[22] + r9)
			r9 = fma(K[16], r5, K[28])
			r5 = fma(K[16], r8, K[26])
			r8 = fma(K[16], r6, K[34])
			r6 = (r9 * W[0][1])
			r7 = (r9 * W[1][1])
			r10 = (r9 * W[2][1])
			r11 = fma(r5, W[0][2], r6)
			r6 = fma(r5, W[1][2], r7)
			r7 = fma(r5, W[2][2], r10)
			r10 = (r9 * W[3][1])
			r12 = fma(r8, W[0][3], r11)
			r11 = fma(r8, W[1][3], r6)
			r6 = fma(r8, W[2][3], r7)
			r7 = fma(r5, W[3][2], r10)
			r10 = (r12 + W[0][4])
			r12 = (r11 + W[1][4])
			r11 = (r6 + W[2][4])
			r6 = fma(r8, W[3][3], r7)
			r7 = (r10 * W[7][1])
			r13 = (r10 * W[6][1])
			r10 = (r11 + 0.05000000074505806)
			r11 = (r9 * W[8][1])
			r14 = (r6 + W[3][4])
			r6 = fma(r12, W[7][2], r7)
			r7 = fma(r12, W[6][2], r13)
			r12 = fma(r5, W[8][2], r11)
			r11 = fma(r10, W[7][3], r6)
			r6 = fma(r10, W[6][3], r7)
			r10 = (r9 * W[11][1])
			r7 = (r9 * W[9][1])
			r9 = fma(r14, W[7][4], r11)
			r11 = fma(r14, W[6][4], r6)
			r6 = (1.0 / r9)
			r9 = fma(r5, W[11][2], r10)
			r10 = fma(r5, W[9][2], r7)
			r7 = fma(r8, W[8][3], r12)
			r12 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[9][3], r10)
			r8 = (r11 * r6)
			r6 = (r12 + W[11][4])
			r12 = (r9 + W[9][4])
			r9 = (r7 + W[8][4])
			r7 = (r8 * r6)
			r2 = r9
			r3 = r12
			r1 = r7
			r4 = r6
			if (not K[10]) then
			else
				r1 = K[14]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

