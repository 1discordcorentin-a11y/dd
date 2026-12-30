-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_start__wind_00.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[14] = r5
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[11] = r2
			if r9 then
				r6 = rsq(r10)
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[18] = r10
			else
				K[18] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r13 = r10
			else
				r13 = 0
			end
			K[25] = r13
			if r12 then
				r13 = (r2 * D[9][2])
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r8 + r7)
			K[20] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[14] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[11] = r11
			end
			if (not r12) then
				K[20] = 0
			end
			if (not r12) then
				K[25] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[16] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[12] = r12
			else
				K[12] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[23] = r12
			else
				K[23] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[16] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r4 + r9)
			r11 = (r9 + r6)
			r2 = (r4 + r6)
			r5 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = fma(r2, 0.5, (-0.5))
			r2 = (r9 * 2.0)
			r10 = (r11 * 0)
			r11 = (r4 * 2.0)
			r7 = floor(r11)
			r11 = floor(r2)
			r2 = (r6 * 2.0)
			r8 = (r3 + 0)
			r14 = floor(r2)
			r2 = (r7 < 0.0)
			r15 = (r2 and 1.0 or 0.0)
			r2 = (r7 > 0.0)
			r7 = (r2 and 1.0 or 0.0)
			r2 = (r11 < 0.0)
			r16 = (r2 and 1.0 or 0.0)
			r2 = (r3 + (-0.5899999737739563))
			r17 = (0.0 - r15)
			r15 = (r17 + r7)
			r17 = fma(r8, 4.9666665010982154, 0)
			r7 = (r11 > 0.0)
			r11 = (r7 and 1.0 or 0.0)
			r7 = fma(r8, 3.2999999006589293, 0)
			r18 = (r14 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(r8, 4.9666665010982154, 0)
			r8 = fma(r2, 0.34146335790159099, 1.8200000524520874)
			r20 = (r14 > 0.0)
			r14 = (r20 and 1.0 or 0.0)
			r20 = fma(r2, 0.74904861543507251, 1.1928900480270386)
			r21 = fma(r2, 0.34146335790159099, 1.8200000524520874)
			r2 = (r3 + (-0.30000001192092896))
			r22 = (0.0 - r16)
			r16 = (r22 + r11)
			r11 = (0.0 - r19)
			r19 = (r11 + r14)
			r11 = (r3 >= 0)
			r14 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0.30000001192092896)
			r22 = (r11 and 1.0 or 0.0)
			r11 = fma(1.137931332151654, r2, 1.4900000095367432)
			r23 = fma(0.69962091440936314, r2, 0.99000000953674316)
			r24 = fma(1.137931332151654, r2, 1.4900000095367432)
			r2 = (r5 * 0)
			r5 = (r12 * 0)
			r12 = fma(r14, 0, 0)
			r25 = fma(r14, 0, 0)
			r26 = fma(r14, 0, 0)
			r27 = (0.0 - r22)
			r28 = fma(r14, r27, r14)
			r14 = fma(r10, 2.0, 0)
			r10 = fma(r2, 2.0, 0)
			r2 = fma(r5, 2.0, 0)
			r5 = (r16 * 0)
			r16 = A.ScaleAttr[4]
			r27 = (r3 >= 0.5899999737739563)
			r29 = (r27 and 1.0 or 0.0)
			r27 = fma(r17, r28, r12)
			r17 = A.ScaleAttr[2]
			r12 = fma(r7, r28, r25)
			r7 = fma(r18, r28, r26)
			r28 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r25 = (0.0 - r29)
			r30 = fma(r22, r25, r22)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = (r19 * 0)
			r19 = (r15 * 0)
			r15 = fma(r24, r30, r7)
			r24 = fma(r11, r30, r27)
			r11 = fma(r23, r30, r12)
			r23 = A.ScaleAttr[3]
			r30 = (0.0 - r3)
			r12 = fma(r29, r30, r29)
			r30 = (r10 * r5)
			r29 = (r14 * r19)
			r27 = fma(r8, r12, r24)
			r24 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r25 = fma(r20, r12, r11)
			r11 = fma(r21, r12, r15)
			r12 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r20 = fma(r30, (-2.0), r10)
			r10 = (r1 + D[2][4])
			r30 = (r2 * r22)
			r31 = (r5 * r28)
			r5 = (r22 * r18)
			r22 = (r19 * r26)
			r19 = fma(r29, (-2.0), r14)
			r29 = (r10 * r10)
			r14 = fma(r30, (-2.0), r2)
			r30 = fma(r31, (-2.0), r28)
			r31 = fma(r5, (-2.0), r18)
			r18 = fma(r3, 1.9600000381469727, r27)
			r27 = fma(r3, 1.5, r25)
			r25 = (r29 * 0)
			r29 = fma(r3, 1.9600000381469727, r11)
			r3 = fma(r22, (-2.0), r26)
			r26 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = (r9 + (-0.5))
			r9 = (r25 * 0.5)
			r22 = (r9 * (-1))
			r9 = (r25 * 0.5)
			r11 = (r9 * 0)
			r9 = (r25 * 0.5)
			r25 = (r9 * 0)
			r9 = fma(r4, 0.17453292012214661, r3)
			r4 = fma(r26, 0, r30)
			r26 = fma(r6, 0, r31)
			r6 = fma(r10, r24, r25)
			r25 = fma(r10, r8, r22)
			r22 = fma(r10, r7, r11)
			r11 = fma(r19, r1, r9)
			r9 = fma(r20, r1, r4)
			r20 = (r27 * r17)
			r17 = fma(r14, r1, r26)
			r26 = (r13 * r18)
			r13 = fma(r6, r16, r12)
			r6 = fma(r25, r16, r21)
			K[27] = (r20 * D[3][3])
			r20 = sin(r11)
			r25 = cos(r11)
			K[28] = (r26 * D[3][2])
			r26 = sin(r9)
			r11 = cos(r9)
			r9 = (r29 * r23)
			K[13] = sin(r17)
			r29 = fma(r22, r16, r15)
			r15 = cos(r17)
			r17 = (r13 * D[6][1])
			r22 = (r13 * D[4][1])
			K[17] = (r9 * D[3][4])
			r9 = (r13 * D[5][1])
			r13 = (r25 * r26)
			r16 = (r20 * r11)
			r23 = (r25 * r11)
			r21 = (r20 * r26)
			r12 = fma(r6, D[4][2], r22)
			K[19] = (r15 * r25)
			r25 = (0.0 - r16)
			K[21] = fma(K[13], r13, r25)
			r25 = fma(r6, D[5][2], r9)
			K[29] = (r15 * r20)
			K[24] = fma(K[13], r21, r23)
			K[7] = (r15 * r11)
			K[8] = (r15 * r26)
			K[26] = fma(K[13], r23, r21)
			r21 = fma(r6, D[6][2], r17)
			r17 = (0.0 - r13)
			K[10] = fma(K[13], r16, r17)
			r16 = fma(r29, D[4][3], r12)
			r12 = fma(r29, D[5][3], r25)
			K[22] = (r16 + D[4][4])
			r16 = fma(r29, D[6][3], r21)
			K[9] = (r12 + D[5][4])
			K[15] = (r16 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[27] * r5)
			r5 = (K[28] * r8)
			r8 = (K[17] * r7)
			r7 = (K[21] * r6)
			r9 = (K[24] * r6)
			r10 = (0.0 * r6)
			r11 = fma(K[19], r5, r7)
			r7 = (K[8] * r6)
			r6 = fma(K[29], r5, r9)
			r9 = fma(0.0, r5, r10)
			r10 = fma(K[26], r8, r11)
			r11 = (0.0 - r5)
			r5 = fma(K[13], r11, r7)
			r11 = fma(K[10], r8, r6)
			r6 = fma(0.0, r8, r9)
			r9 = (0.0 + r10)
			r10 = fma(K[7], r8, r5)
			r8 = (0.0 + r11)
			r11 = (r9 * K[30])
			r5 = (0.0 + r10)
			r10 = (r9 * K[18])
			r7 = (r9 * K[14])
			r9 = fma(r8, K[25], r11)
			r11 = (r6 + 1.0)
			r6 = fma(r8, K[20], r10)
			r10 = fma(r8, K[11], r7)
			r8 = fma(r5, K[12], r9)
			r9 = fma(r5, K[23], r6)
			r6 = fma(r5, K[16], r10)
			r10 = fma(K[22], r11, r8)
			r8 = fma(K[9], r11, r9)
			r9 = (r10 * W[9][1])
			r5 = fma(K[15], r11, r6)
			r11 = (r10 * W[8][1])
			r6 = fma(r8, W[9][2], r9)
			r9 = (r10 * W[10][1])
			r7 = fma(r8, W[8][2], r11)
			r11 = (r10 * W[11][1])
			r10 = fma(r5, W[9][3], r6)
			r6 = fma(r8, W[10][2], r9)
			r9 = fma(r5, W[8][3], r7)
			r7 = fma(r8, W[11][2], r11)
			r11 = (r10 + W[9][4])
			r10 = fma(r5, W[10][3], r6)
			r6 = (r9 + W[8][4])
			r9 = fma(r5, W[11][3], r7)
			r5 = (r10 + W[10][4])
			r10 = (r9 + W[11][4])
			r4 = r6
			r3 = r11
			r1 = r5
			r2 = r10
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

