-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_muzzle__wind.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r5 = A.ScaleAttr[1]
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r10)
			r12 = (r6 > 0.0)
			r6 = (r9 > 0.0)
			r9 = (r11 > 0.0)
			if r12 then
				r11 = rsq(r2)
				r2 = r11
			else
				r2 = 0
			end
			r11 = r2
			if (not r12) then
				r11 = 0
			end
			K[11] = r11
			if r6 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = (r7 + r5)
			r5 = r8
			if r9 then
				r7 = rsq(r10)
				r10 = r7
			else
				r10 = 0
			end
			r7 = r10
			if r12 then
				r10 = (r11 * D[8][1])
				r13 = r10
			else
				r13 = 0
			end
			K[14] = r13
			if r12 then
				r13 = (r11 * D[9][1])
				K[10] = r13
			else
				K[10] = 0
			end
			if r6 then
				r13 = (r8 * D[8][2])
				r10 = r13
			else
				r10 = 0
			end
			K[12] = r10
			if r6 then
				r10 = (r8 * D[9][2])
				r13 = r10
			else
				r13 = 0
			end
			K[30] = r13
			if r12 then
				r13 = (r11 * D[10][1])
				K[11] = r13
			end
			if r6 then
				r13 = (r8 * D[10][2])
				r5 = r13
			end
			K[17] = r5
			if (not r12) then
				K[14] = 0
			end
			if (not r6) then
				K[17] = 0
			end
			if (not r6) then
				K[30] = 0
			end
			if (not r6) then
				K[12] = 0
			end
			if (not r9) then
				r7 = 0
			end
			K[16] = r7
			if r9 then
				r6 = (r7 * D[8][3])
				r12 = r6
			else
				r12 = 0
			end
			K[8] = r12
			if r9 then
				r12 = (r7 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r12 = (r7 * D[10][3])
				K[16] = r12
			end
			if (not r9) then
				K[8] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r12 = (r4 * 2.0)
			r7 = floor(r12)
			r12 = (r7 > 0.0)
			r6 = (r12 and 1.0 or 0.0)
			r12 = (r9 * 2.0)
			r5 = (r7 < 0.0)
			r7 = (r5 and 1.0 or 0.0)
			r5 = A.RandomAttr[3]
			r13 = floor(r12)
			r12 = (r3 + 0)
			r8 = (r3 + (-0.20999999344348907))
			r11 = (0.0 - r7)
			r7 = (r6 + r11)
			r6 = (r3 >= 0)
			r11 = (r6 and 1.0 or 0.0)
			r6 = fma(r12, 3.4285716718557007, 0)
			r10 = (r13 > 0.0)
			r14 = (r10 and 1.0 or 0.0)
			r10 = fma(r8, 1.0126581590845314, 0.72000002861022949)
			r15 = (r13 < 0.0)
			r13 = (r15 and 1.0 or 0.0)
			r15 = fma(r12, 3.4285716718557007, 0)
			r16 = (r5 * 2.0)
			r17 = fma(r12, 3.4285716718557007, 0)
			r12 = floor(r16)
			r16 = fma(r8, 1.0126581590845314, 0.72000002861022949)
			r18 = fma(r11, 0, 0)
			r19 = (r4 + r9)
			r20 = fma(r8, 1.0126581590845314, 0.72000002861022949)
			r8 = (r4 + r5)
			r21 = (r3 >= 0.20999999344348907)
			r22 = (r21 and 1.0 or 0.0)
			r21 = fma(r11, 0, 0)
			r23 = fma(r19, 0.5, (-0.5))
			r19 = fma(r8, 0.5, (-0.5))
			r8 = fma(r11, 0, 0)
			r24 = (0.0 - r22)
			r25 = fma(r11, r24, r11)
			r11 = (r23 * 0)
			r23 = (r12 > 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (0.0 - r13)
			r13 = (r14 + r23)
			r23 = (r12 < 0.0)
			r12 = (r23 and 1.0 or 0.0)
			r23 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = (r9 + r5)
			r28 = (0.0 - r12)
			r12 = (r24 + r28)
			r28 = (r3 >= 1)
			r3 = (r28 and 1.0 or 0.0)
			r28 = fma(r15, r25, r18)
			r15 = fma(r11, 2.0, 0)
			r11 = fma(r6, r25, r8)
			r6 = A.ScaleAttr[2]
			r8 = (r13 * 0)
			r13 = A.ScaleAttr[3]
			r18 = (0.0 - r3)
			r24 = fma(r22, r18, r22)
			r22 = (r12 * 0)
			r12 = fma(r27, 0.5, (-0.5))
			r27 = (r19 * 0)
			r19 = (r7 * 0)
			r7 = fma(r16, r24, r28)
			r28 = fma(r17, r25, r21)
			r21 = fma(r10, r24, r11)
			r10 = (r15 * r8)
			r11 = (r8 * r23)
			r8 = (r22 * r14)
			r25 = (r12 * 0)
			r12 = fma(r27, 2.0, 0)
			r27 = (r19 * r26)
			r17 = fma(r20, r24, r28)
			r24 = fma(r10, (-2.0), r15)
			r10 = fma(r11, (-2.0), r23)
			r23 = fma(r8, (-2.0), r14)
			r14 = fma(r25, 2.0, 0)
			r25 = fma(r27, (-2.0), r26)
			r27 = (r12 * r19)
			r19 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = (r14 * r22)
			r22 = (r9 + (-0.5))
			r9 = fma(r27, (-2.0), r12)
			r12 = fma(r4, 6.2831854820251465, r25)
			r25 = fma(r19, 0, r10)
			r10 = fma(r5, (-2.0), r14)
			r5 = fma(r22, 0, r23)
			r22 = fma(r3, 1.5199999809265137, r7)
			r7 = fma(r9, r1, r12)
			r9 = A.ScaleAttr[4]
			r12 = fma(r24, r1, r25)
			r24 = fma(r3, 1.5199999809265137, r21)
			r21 = fma(r10, r1, r5)
			r5 = (r22 * r6)
			r6 = A.LocalVecAttr[1]
			r22 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r25 = fma(r3, 1.5199999809265137, r17)
			r17 = sin(r7)
			r3 = cos(r7)
			r7 = (r1 + D[2][4])
			r1 = A.LocalPosAttr[1]
			r23 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r19 = cos(r12)
			r4 = sin(r12)
			r12 = (r2 * r24)
			K[28] = sin(r21)
			r24 = (r7 * r7)
			r2 = cos(r21)
			K[25] = (r5 * D[3][3])
			r5 = (r25 * r13)
			K[19] = (r12 * D[3][2])
			r12 = (r24 * 0)
			r24 = (r17 * r19)
			r25 = (r3 * r4)
			r13 = (r17 * r4)
			r21 = (r3 * r19)
			r27 = (r12 * 0.5)
			r26 = (r27 * 0)
			r27 = (r12 * 0.5)
			r8 = (r27 * (-1))
			r27 = (r12 * 0.5)
			r12 = (r27 * 0)
			r27 = (0.0 - r24)
			K[13] = fma(K[28], r25, r27)
			K[27] = (r5 * D[3][4])
			K[23] = (r3 * r2)
			K[22] = fma(K[28], r13, r21)
			K[24] = (r4 * r2)
			r4 = fma(r7, r6, r26)
			K[21] = fma(K[28], r21, r13)
			K[20] = (r17 * r2)
			r17 = fma(r7, r22, r8)
			r8 = (0.0 - r25)
			K[26] = fma(K[28], r24, r8)
			r8 = fma(r4, r9, r1)
			r4 = fma(r7, r10, r12)
			K[29] = (r19 * r2)
			r19 = fma(r17, r9, r23)
			r23 = (r8 * D[4][1])
			r17 = (r8 * D[6][1])
			r2 = (r8 * D[5][1])
			r8 = fma(r4, r9, r14)
			r9 = fma(r19, D[4][2], r23)
			r23 = fma(r19, D[5][2], r2)
			r2 = fma(r8, D[4][3], r9)
			r9 = fma(r19, D[6][2], r17)
			r19 = fma(r8, D[5][3], r23)
			K[18] = (r2 + D[4][4])
			K[9] = (r19 + D[5][4])
			r19 = fma(r8, D[6][3], r9)
			K[15] = (r19 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[25] * r8)
			r8 = (K[19] * r6)
			r6 = (r5 * K[13])
			r9 = (K[27] * r7)
			r7 = (r5 * K[22])
			r10 = fma(r8, K[23], r6)
			r6 = (r5 * K[24])
			r11 = fma(r8, K[20], r7)
			r7 = fma(K[21], r9, r10)
			r10 = (0.0 - r8)
			r12 = fma(K[28], r10, r6)
			r10 = fma(K[26], r9, r11)
			r11 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(K[29], r9, r12)
			r12 = (0.0 + r10)
			r10 = (r11 * K[14])
			r6 = fma(0.0, r8, r7)
			r7 = (r11 * K[10])
			r8 = (0.0 + r5)
			r5 = fma(r12, K[12], r10)
			r10 = fma(0.0, r9, r6)
			r6 = fma(r12, K[30], r7)
			r7 = fma(r8, K[8], r5)
			r5 = (r10 + 1.0)
			r10 = (r11 * K[11])
			r11 = fma(r8, K[7], r6)
			r6 = fma(K[18], r5, r7)
			r7 = fma(r12, K[17], r10)
			r12 = fma(K[9], r5, r11)
			r11 = (r6 * W[11][1])
			r10 = (r6 * W[10][1])
			r9 = (r6 * W[9][1])
			r13 = fma(r8, K[16], r7)
			r7 = (r6 * W[8][1])
			r6 = fma(r12, W[11][2], r11)
			r11 = fma(r12, W[10][2], r10)
			r10 = fma(r12, W[9][2], r9)
			r9 = fma(K[15], r5, r13)
			r13 = fma(r12, W[8][2], r7)
			r7 = fma(r9, W[11][3], r6)
			r6 = fma(r9, W[10][3], r11)
			r11 = fma(r9, W[9][3], r10)
			r10 = fma(r9, W[8][3], r13)
			r9 = (r7 + W[11][4])
			r7 = (r6 + W[10][4])
			r6 = (r11 + W[9][4])
			r11 = (r10 + W[8][4])
			r2 = r11
			r4 = r6
			r1 = r7
			r3 = r9
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

