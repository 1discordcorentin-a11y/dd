-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_sign__rock01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r13 = (r5 > 0.0)
			r5 = r9
			r9 = r10
			if r11 then
				r14 = rsq(r2)
				r2 = r14
			else
				r2 = 0
			end
			r14 = r2
			if (not r11) then
				r14 = 0
			end
			K[29] = r14
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r13 then
				r15 = rsq(r10)
				r5 = r15
			end
			if r11 then
				r15 = (r14 * D[8][1])
				K[18] = r15
			else
				K[18] = 0
			end
			if r11 then
				r15 = (r14 * D[9][1])
				K[34] = r15
			else
				K[34] = 0
			end
			if r12 then
				r15 = (r8 * D[8][2])
				r10 = r15
			else
				r10 = 0
			end
			K[15] = r10
			if r12 then
				r10 = (r8 * D[9][2])
				r15 = r10
			else
				r15 = 0
			end
			r10 = (r7 + r6)
			K[14] = r15
			if r11 then
				r11 = (r14 * D[10][1])
				K[29] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[17] = r2
			if (not r12) then
				K[17] = 0
			end
			if (not r12) then
				K[14] = 0
			end
			if (not r12) then
				K[15] = 0
			end
			if (not r13) then
				r9 = 0
			end
			K[16] = r9
			if r13 then
				r9 = (r5 * D[8][3])
				r12 = r9
			else
				r12 = 0
			end
			K[10] = r12
			if r13 then
				r12 = (r5 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r13 then
				r12 = (r5 * D[10][3])
				K[16] = r12
			end
			if (not r13) then
				K[10] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[3]
			r12 = A.RandomAttr[2]
			r5 = (r4 + r13)
			r9 = (r4 + r12)
			r2 = (r12 + r13)
			r11 = fma(r9, 0.5, (-0.5))
			r9 = fma(r2, 0.5, (-0.5))
			r2 = fma(r5, 0.5, (-0.5))
			r5 = (r4 * 2.0)
			r8 = floor(r5)
			r5 = (r12 * 2.0)
			r14 = floor(r5)
			r5 = (r13 * 2.0)
			r15 = floor(r5)
			r5 = (r3 + 0)
			r6 = (r3 + (-0.14000000059604645))
			r7 = (r8 < 0.0)
			r16 = (r7 and 1.0 or 0.0)
			r7 = (r8 > 0.0)
			r8 = (r7 and 1.0 or 0.0)
			r7 = (r15 < 0.0)
			r17 = (r7 and 1.0 or 0.0)
			r7 = fma(r5, 0, 1.0800000429153442)
			r18 = (r14 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(r5, 0, 1.0800000429153442)
			r20 = (r14 > 0.0)
			r14 = (r20 and 1.0 or 0.0)
			r20 = fma(r5, 0, 1.0800000429153442)
			r5 = (r15 > 0.0)
			r15 = (r5 and 1.0 or 0.0)
			r5 = fma((-0.37837842300566937), r6, 1.0800000429153442)
			r21 = fma((-0.37837842300566937), r6, 1.0800000429153442)
			r22 = fma((-0.37837842300566937), r6, 1.0800000429153442)
			r6 = (0.0 - r16)
			r16 = (r6 + r8)
			r6 = (0.0 - r19)
			r19 = (r6 + r14)
			r14 = (0.0 - r17)
			r17 = (r14 + r15)
			r15 = (r3 + (-0.87999999523162842))
			r14 = (r11 * 0.01745329238474369)
			r11 = (r9 * 0.01745329238474369)
			r9 = (r2 * 0.01745329238474369)
			r2 = fma(r15, (-6.6666665010982156), 0.80000001192092896)
			r6 = fma(r15, (-6.6666665010982156), 0.80000001192092896)
			r8 = fma(r14, 2.0, 0.087266460061073303)
			r14 = fma(r11, 2.0, 0.087266460061073303)
			r11 = fma(r15, (-6.6666665010982156), 0.80000001192092896)
			r15 = (r3 >= 0)
			r23 = (r15 and 1.0 or 0.0)
			r15 = fma(r9, 2.0, 0.087266460061073303)
			r9 = (r1 * (-0.014499555797527194))
			r24 = (r3 >= 0.14000000059604645)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(r23, (-1.0800000429153442), 1.0800000429153442)
			r26 = fma(r23, (-1.0800000429153442), 1.0800000429153442)
			r27 = fma(r23, (-1.0800000429153442), 1.0800000429153442)
			r28 = (0.0 - r25)
			r29 = fma(r23, r28, r23)
			r23 = exp2(r9)
			r9 = fma(r7, r29, r24)
			r7 = fma(r18, r29, r26)
			r26 = (r3 >= 0.87999999523162842)
			r18 = (r26 and 1.0 or 0.0)
			r26 = fma(r20, r29, r27)
			r27 = (0.0 - r18)
			r29 = fma(r25, r27, r25)
			r27 = fma(r23, (-100.00009536752259), 100.00009536752259)
			r23 = (r19 * 1)
			r19 = (r17 * 1)
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = fma(r5, r29, r9)
			r9 = A.InitRotateAttr[1]
			r5 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r20 = fma(r21, r29, r7)
			r7 = fma(r22, r29, r26)
			r26 = (0.0 - r3)
			r29 = fma(r18, r26, r18)
			r18 = (r16 * 1)
			r16 = (r8 * r23)
			r26 = (r14 * r19)
			r22 = fma(r2, r29, r17)
			r2 = fma(r6, r29, r20)
			r6 = fma(r11, r29, r7)
			r7 = (r15 * r18)
			r29 = fma(r16, (-2.0), r8)
			r8 = (r1 + D[2][4])
			r1 = fma(r26, (-2.0), r14)
			r26 = fma(r7, (-2.0), r15)
			r15 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r16 = (r23 * r9)
			r23 = (r8 * r8)
			r11 = (r18 * r25)
			r18 = fma(r16, (-2.0), r9)
			r16 = (r19 * r5)
			r19 = (r23 * 0.0030000000260770321)
			r23 = fma(r16, (-2.0), r5)
			r5 = fma(r11, (-2.0), r25)
			r25 = (r19 * 0.5)
			r11 = (r25 * 0)
			r25 = (r19 * 0.5)
			r16 = (r25 * (-1))
			r25 = (r19 * 0.5)
			r19 = (r25 * 0)
			r25 = (r12 + (-0.5))
			r12 = A.ScaleAttr[2]
			r9 = fma(r3, 0, r22)
			r22 = A.ScaleAttr[3]
			r20 = fma(r3, 0, r2)
			r2 = fma(r3, 0, r6)
			r3 = (r13 + (-0.5))
			r13 = (r4 + (-0.5))
			r4 = fma(r8, r15, r11)
			r15 = fma(r8, r7, r16)
			r16 = fma(r8, r14, r19)
			r19 = A.ScaleAttr[4]
			r14 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r11 = fma(r25, 6.2831854820251465, r23)
			r25 = fma(r3, 6.2831854820251465, r5)
			r5 = fma(r13, 6.2831854820251465, r18)
			r18 = fma(r1, r27, r11)
			r11 = fma(r26, r27, r25)
			r26 = fma(r29, r27, r5)
			r27 = (r10 * r9)
			r10 = (r20 * r12)
			r12 = (r2 * r22)
			r2 = fma(r15, r19, r8)
			K[19] = (r27 * D[3][2])
			r27 = fma(r16, r19, r7)
			r7 = fma(r4, r19, r14)
			K[8] = (r12 * D[3][4])
			K[9] = (r10 * D[3][3])
			r10 = cos(r11)
			r12 = sin(r11)
			r11 = sin(r18)
			r14 = cos(r26)
			r19 = cos(r18)
			r18 = (r7 * D[4][1])
			r4 = (r7 * D[6][1])
			r16 = (r7 * D[5][1])
			r7 = fma(r2, D[4][2], r18)
			K[22] = sin(r26)
			r26 = fma(r2, D[6][2], r4)
			r4 = (r12 * r11)
			r18 = (r10 * r11)
			K[24] = (r14 * r11)
			r11 = (r10 * r19)
			K[25] = (r14 * r10)
			r10 = (r19 * r12)
			K[26] = (r14 * r12)
			K[27] = (r14 * r19)
			r19 = fma(r2, D[5][2], r16)
			r16 = fma(r27, D[6][3], r26)
			r26 = fma(r27, D[4][3], r7)
			r7 = (0.0 - r18)
			K[31] = fma(K[22], r10, r7)
			r7 = (0.0 - r10)
			K[32] = fma(K[22], r18, r7)
			r7 = fma(r27, D[5][3], r19)
			K[13] = fma(K[22], r4, r11)
			K[12] = fma(K[22], r11, r4)
			K[21] = (r26 + D[4][4])
			K[20] = (r7 + D[5][4])
			r7 = (0.0 - W[17][1])
			r26 = (K[21] + r7)
			K[23] = (r16 + D[6][4])
			r16 = (0.0 - W[17][2])
			r7 = (K[20] + r16)
			r16 = (r26 * r26)
			r26 = (0.0 - W[17][3])
			r11 = (K[23] + r26)
			r26 = fma(r7, r7, r16)
			r16 = fma(r11, r11, r26)
			r11 = sqrt(r16)
			r16 = mn(r11, 2)
			K[33] = (r16 * 0.5)
			K[30] = (0.0 - K[21])
			K[28] = (0.0 - K[20])
			K[11] = (0.0 - K[23])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[19] * r8)
			r8 = (K[8] * r7)
			r7 = (K[9] * r5)
			r5 = (K[32] * r8)
			r9 = (K[25] * r8)
			r10 = (K[12] * r8)
			r11 = (0.0 * r8)
			r8 = fma(K[13], r6, r5)
			r5 = fma(K[26], r6, r9)
			r9 = fma(0.0, r6, r11)
			r11 = fma(K[31], r6, r10)
			r10 = (0.0 - r7)
			r6 = fma(K[24], r10, r8)
			r8 = fma(K[22], r7, r5)
			r5 = (0.0 + r6)
			r6 = (0.0 - r7)
			r10 = fma(0.0, r6, r9)
			r9 = (0.0 - r7)
			r7 = fma(K[27], r9, r11)
			r9 = (0.0 + r8)
			r8 = (r5 * K[18])
			r11 = (r5 * K[34])
			r6 = (0.0 + r7)
			r7 = fma(r9, K[15], r8)
			r8 = (r5 * K[29])
			r5 = fma(r9, K[14], r11)
			r11 = (r10 + 1.0)
			r10 = fma(r6, K[10], r7)
			r7 = fma(r9, K[17], r8)
			r9 = fma(r6, K[7], r5)
			r5 = fma(K[21], r11, r10)
			r10 = fma(r6, K[16], r7)
			r6 = fma(K[20], r11, r9)
			r9 = (K[30] + r5)
			r5 = fma(K[23], r11, r10)
			r10 = (K[28] + r6)
			r6 = fma(K[33], r9, K[21])
			r9 = (K[11] + r5)
			r5 = fma(K[33], r10, K[20])
			r10 = fma(K[33], r9, K[23])
			r9 = (r6 * W[10][1])
			r11 = (r6 * W[8][1])
			r7 = fma(r5, W[10][2], r9)
			r9 = fma(r5, W[8][2], r11)
			r11 = (r6 * W[9][1])
			r8 = (r6 * W[11][1])
			r6 = fma(r10, W[10][3], r7)
			r7 = fma(r5, W[9][2], r11)
			r11 = fma(r10, W[8][3], r9)
			r9 = fma(r5, W[11][2], r8)
			r8 = fma(r10, W[9][3], r7)
			r7 = fma(r10, W[11][3], r9)
			r9 = (r6 + W[10][4])
			r6 = (r11 + W[8][4])
			r1 = r9
			r9 = (r7 + W[11][4])
			r2 = r6
			r6 = (r8 + W[9][4])
			r3 = r9
			r4 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

