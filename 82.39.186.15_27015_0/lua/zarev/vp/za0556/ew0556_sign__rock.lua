-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_sign__rock.lua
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = A.ScaleAttr[1]
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r10)
			r12 = (r7 > 0.0)
			r13 = (r9 > 0.0)
			r9 = (r11 > 0.0)
			r11 = r7
			r7 = r5
			if r12 then
				r14 = rsq(r2)
				r11 = r14
			end
			r14 = (r8 + r5)
			r5 = r11
			if r13 then
				r11 = rsq(r6)
				r6 = r11
			else
				r6 = 0
			end
			r11 = r6
			if (not r12) then
				r5 = 0
			end
			K[28] = r5
			if (not r12) then
				r7 = 0
			end
			K[18] = r7
			if r9 then
				r7 = rsq(r10)
				r10 = r7
			else
				r10 = 0
			end
			r7 = r10
			if r12 then
				r10 = (r5 * D[8][1])
				K[18] = r10
			end
			if r12 then
				r10 = (r5 * D[9][1])
				K[11] = r10
			else
				K[11] = 0
			end
			if r13 then
				r10 = (r6 * D[8][2])
				r8 = r10
			else
				r8 = 0
			end
			K[19] = r8
			if r13 then
				r8 = (r6 * D[9][2])
				r10 = r8
			else
				r10 = 0
			end
			K[13] = r10
			if r12 then
				r12 = (r5 * D[10][1])
				K[28] = r12
			end
			if r13 then
				r12 = (r6 * D[10][2])
				r11 = r12
			end
			K[26] = r11
			if (not r13) then
				K[26] = 0
			end
			if (not r13) then
				K[13] = 0
			end
			if (not r13) then
				K[19] = 0
			end
			if (not r9) then
				r7 = 0
			end
			K[27] = r7
			if r9 then
				r13 = (r7 * D[8][3])
				K[24] = r13
			else
				K[24] = 0
			end
			if r9 then
				r13 = (r7 * D[9][3])
				K[7] = r13
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r7 * D[10][3])
				K[27] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r7 = A.RandomAttr[3]
			r13 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r6 = (r4 + r9)
			r5 = (r3 + (-0.34999999403953552))
			r10 = (r9 + r7)
			r8 = (r4 + r7)
			r2 = fma(r6, 0.5, (-0.5))
			r6 = fma(r10, 0.5, (-0.5))
			r10 = fma(r8, 0.5, (-0.5))
			r8 = (r13 * D[6][1])
			r15 = (r13 * D[4][1])
			r16 = (r13 * D[5][1])
			r13 = fma(r11, D[6][2], r8)
			r8 = fma(r11, D[4][2], r15)
			r15 = fma(r11, D[5][2], r16)
			r11 = fma(r12, D[4][3], r8)
			r8 = fma(r12, D[5][3], r15)
			r15 = (r4 * 2.0)
			r16 = floor(r15)
			r15 = fma(r12, D[6][3], r13)
			r13 = (r2 * 0.01745329238474369)
			r2 = (r16 < 0.0)
			r12 = (r2 and 1.0 or 0.0)
			r2 = (r16 > 0.0)
			r16 = (r2 and 1.0 or 0.0)
			r2 = (r9 * 2.0)
			r17 = floor(r2)
			r2 = (r3 + 0)
			r18 = fma((-0.61538457306179106), r5, 1)
			r19 = (0.0 - r12)
			r12 = (r19 + r16)
			r19 = (r7 * 2.0)
			r16 = (r10 * 0.01745329238474369)
			r10 = floor(r19)
			r19 = fma((-0.61538457306179106), r5, 1)
			r20 = (r3 + (-0.10000000149011612))
			r21 = fma((-0.61538457306179106), r5, 1)
			r5 = fma(9.4999997392296827, r2, 0)
			r22 = fma(9.4999997392296827, r2, 0)
			r23 = fma(9.4999997392296827, r2, 0)
			r2 = (r6 * 0.01745329238474369)
			r6 = (r3 >= 0)
			r24 = (r6 and 1.0 or 0.0)
			r6 = (r3 >= 0.10000000149011612)
			r25 = (r6 and 1.0 or 0.0)
			r6 = fma(0.20000005364418189, r20, 0.94999998807907104)
			r26 = fma(0.20000005364418189, r20, 0.94999998807907104)
			r27 = fma(0.20000005364418189, r20, 0.94999998807907104)
			r20 = (r17 < 0.0)
			r28 = (r20 and 1.0 or 0.0)
			r20 = fma(r13, 2.0, 0.087266460061073303)
			r13 = fma(r2, 2.0, 0.087266460061073303)
			r2 = fma(r16, 2.0, 0.087266460061073303)
			r16 = (r17 > 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma(r24, 0, 0)
			r29 = fma(r24, 0, 0)
			r30 = fma(r24, 0, 0)
			r31 = (0.0 - r25)
			r32 = fma(r24, r31, r24)
			r24 = (0.0 - r28)
			r28 = (r24 + r17)
			r17 = (r10 < 0.0)
			r24 = (r17 and 1.0 or 0.0)
			r17 = fma(r5, r32, r16)
			r16 = (r10 > 0.0)
			r10 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r24)
			r24 = (r16 + r10)
			r10 = fma(r22, r32, r29)
			r29 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r16 = A.InitRotateAttr[3]
			r5 = (r3 >= 0.34999999403953552)
			r31 = (r5 and 1.0 or 0.0)
			r5 = fma(r23, r32, r30)
			r23 = (r28 * 1)
			r28 = (r3 >= 1)
			r3 = (r28 and 1.0 or 0.0)
			r28 = (r12 * 1)
			r12 = (0.0 - r31)
			r32 = fma(r25, r12, r25)
			r25 = (r1 * (-0.014499555797527194))
			r1 = (0.0 - r3)
			r12 = fma(r31, r1, r31)
			r31 = (r24 * 1)
			r24 = fma(r6, r32, r10)
			r10 = fma(r27, r32, r5)
			r5 = (r20 * r23)
			r27 = (r23 * r29)
			r23 = exp2(r25)
			r25 = fma(r18, r12, r24)
			r24 = fma(r21, r12, r10)
			r10 = fma(r5, (-2.0), r20)
			r5 = fma(r26, r32, r17)
			r17 = fma(r27, (-2.0), r29)
			r27 = fma(r23, (-100.00009536752259), 100.00009536752259)
			r23 = fma(r19, r12, r5)
			K[15] = (r11 + D[4][4])
			r11 = (r13 * r31)
			r19 = (r31 * r22)
			r31 = (r2 * r28)
			K[23] = (r8 + D[5][4])
			r8 = (0.0 - W[17][1])
			r5 = (K[15] + r8)
			r8 = fma(r31, (-2.0), r2)
			r31 = (r28 * r16)
			r28 = (0.0 - W[17][2])
			r2 = (K[23] + r28)
			r28 = (r5 * r5)
			r5 = fma(r11, (-2.0), r13)
			r11 = fma(r19, (-2.0), r22)
			r22 = fma(r31, (-2.0), r16)
			r16 = fma(r2, r2, r28)
			r2 = (r7 + (-0.5))
			r7 = (r9 + (-0.5))
			r9 = fma(r3, 0.60000002384185791, r23)
			r23 = fma(r3, 0.60000002384185791, r24)
			r24 = fma(r2, 6.2831854820251465, r22)
			r2 = A.ScaleAttr[3]
			r22 = fma(r7, 6.2831854820251465, r11)
			r11 = (r4 + (-0.5))
			r4 = A.ScaleAttr[2]
			r7 = (r14 * r9)
			r14 = fma(r3, 0.60000002384185791, r25)
			K[32] = (r15 + D[6][4])
			r15 = fma(r11, 6.2831854820251465, r17)
			r11 = (0.0 - W[17][3])
			r17 = (K[32] + r11)
			r11 = (r23 * r2)
			r2 = (r14 * r4)
			r4 = fma(r8, r27, r24)
			r8 = fma(r5, r27, r22)
			r5 = fma(r10, r27, r15)
			K[21] = (r2 * D[3][3])
			r2 = fma(r17, r17, r16)
			r17 = sqrt(r2)
			K[20] = (r7 * D[3][2])
			r7 = cos(r5)
			K[17] = (r11 * D[3][4])
			K[16] = sin(r5)
			r5 = cos(r4)
			r11 = sin(r4)
			r4 = mn(r17, 2)
			r17 = cos(r8)
			r2 = sin(r8)
			K[30] = (r4 * 0.5)
			K[34] = (r7 * r5)
			K[33] = (r7 * r11)
			r4 = (r5 * r17)
			r8 = (r5 * r2)
			K[8] = (r7 * r2)
			K[9] = (r7 * r17)
			r7 = (r17 * r11)
			r17 = (r11 * r2)
			r2 = (0.0 - r7)
			K[10] = fma(K[16], r8, r2)
			r2 = (0.0 - r8)
			K[31] = fma(K[16], r7, r2)
			K[12] = fma(K[16], r4, r17)
			K[14] = fma(K[16], r17, r4)
			K[29] = (0.0 - K[15])
			K[22] = (0.0 - K[23])
			K[25] = (0.0 - K[32])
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
			r6 = (K[21] * r5)
			r5 = (K[20] * r8)
			r8 = (K[17] * r7)
			r7 = (r6 * K[34])
			r9 = fma(r5, K[33], r7)
			r7 = (r6 * K[10])
			r10 = (0.0 * r6)
			r11 = (r6 * K[12])
			r6 = fma(r5, K[14], r7)
			r7 = fma(0.0, r5, r10)
			r10 = fma(r5, K[31], r11)
			r11 = fma(K[8], r8, r6)
			r6 = (0.0 - r8)
			r5 = fma(K[16], r6, r9)
			r9 = fma(K[9], r8, r10)
			r10 = (0.0 + r11)
			r11 = (0.0 + r5)
			r5 = fma(0.0, r8, r7)
			r8 = (r10 * K[18])
			r7 = (r10 * K[11])
			r6 = (r10 * K[28])
			r10 = (0.0 + r9)
			r9 = fma(r11, K[19], r8)
			r8 = fma(r11, K[13], r7)
			r7 = (r5 + 1.0)
			r5 = fma(r11, K[26], r6)
			r6 = fma(r10, K[24], r9)
			r9 = fma(r10, K[7], r8)
			r8 = fma(r10, K[27], r5)
			r10 = fma(K[15], r7, r6)
			r6 = fma(K[23], r7, r9)
			r9 = fma(K[32], r7, r8)
			r7 = (K[29] + r10)
			r10 = (K[22] + r6)
			r6 = (K[25] + r9)
			r9 = fma(K[30], r7, K[15])
			r7 = fma(K[30], r10, K[23])
			r10 = fma(K[30], r6, K[32])
			r6 = (r9 * W[0][1])
			r8 = (r9 * W[1][1])
			r5 = fma(r7, W[0][2], r6)
			r6 = (r9 * W[2][1])
			r11 = fma(r7, W[1][2], r8)
			r8 = fma(r10, W[0][3], r5)
			r5 = fma(r7, W[2][2], r6)
			r6 = fma(r10, W[1][3], r11)
			r11 = (r8 + W[0][4])
			r8 = fma(r10, W[2][3], r5)
			r5 = (r6 + W[1][4])
			r6 = (r8 + W[2][4])
			r8 = (r11 * W[6][1])
			r12 = (r11 * W[7][1])
			r11 = fma(r5, W[6][2], r8)
			r8 = fma(r5, W[7][2], r12)
			r5 = (r6 + 0)
			r6 = (r9 * W[3][1])
			r12 = fma(r7, W[3][2], r6)
			r6 = fma(r5, W[6][3], r11)
			r11 = fma(r5, W[7][3], r8)
			r8 = fma(r10, W[3][3], r12)
			r12 = (r8 + W[3][4])
			r8 = (r9 * W[11][1])
			r5 = fma(r12, W[7][4], r11)
			r11 = fma(r12, W[6][4], r6)
			r6 = (1.0 / r5)
			r5 = (r9 * W[9][1])
			r12 = fma(r7, W[11][2], r8)
			r8 = (r9 * W[8][1])
			r9 = fma(r7, W[9][2], r5)
			r5 = fma(r10, W[11][3], r12)
			r12 = fma(r7, W[8][2], r8)
			r8 = (r11 * r6)
			r6 = fma(r10, W[9][3], r9)
			r9 = (r5 + W[11][4])
			r5 = fma(r10, W[8][3], r12)
			r3 = r9
			r12 = (r6 + W[9][4])
			r6 = (r5 + W[8][4])
			r4 = r12
			r12 = (r9 * r8)
			r2 = r6
			r1 = r12
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

