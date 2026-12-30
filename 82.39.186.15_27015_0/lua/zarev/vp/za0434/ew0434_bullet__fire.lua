-- oink.industries
-- lua source: lua/zarev/vp/za0434/ew0434_bullet__fire.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
		r2 = r3
		if K[5] then
			r2 = W[18][2]
		end
		if K[5] then
			r3 = (r2 * 5.0)
			K[4] = f2i(r3)
		end
		if (not K[6]) then
		else
			r3 = A.RandomAttr[1]
			r2 = A.RandomAttr[3]
			r4 = A.RandomAttr[2]
			r5 = (D[9][1] * D[9][1])
			r6 = (D[8][1] * D[8][1])
			r7 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][2], D[8][2], r6)
			r6 = fma(D[10][2], D[10][2], r7)
			r7 = (r3 + r2)
			r9 = (r3 + r4)
			r10 = (r4 + r2)
			r11 = (r2 * 2.0)
			r12 = fma(r7, 0.5, (-0.5))
			r7 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = A.ScaleAttr[1]
			r13 = A.ScaleAttr[2]
			r14 = A.ScaleAttr[3]
			r15 = (r7 * 0)
			r7 = (r9 * 0)
			r9 = mn(0.0, r3)
			K[15] = fma(D[8][3], D[8][3], r5)
			K[10] = fma(D[9][3], D[9][3], r8)
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			r8 = floor(r11)
			r11 = fma(D[10][3], D[10][3], r6)
			r6 = (r4 * 2.0)
			r5 = floor(r6)
			r6 = (r14 * 1)
			r14 = (r9 + r10)
			r10 = sqrt(K[15])
			r9 = (r12 * 0)
			K[29] = (r6 * D[3][4])
			r6 = fma(r15, 2.0, 0)
			r15 = (r13 * 1)
			r13 = (r3 * 2.0)
			r12 = (r8 < 0.0)
			r16 = (r12 and 1.0 or 0.0)
			r12 = floor(r13)
			r13 = (r8 > 0.0)
			r8 = (r13 and 1.0 or 0.0)
			K[7] = (r15 * D[3][3])
			r15 = (r5 < 0.0)
			r13 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r16)
			r16 = (r15 + r8)
			r15 = (r5 > 0.0)
			r5 = (r15 and 1.0 or 0.0)
			r15 = sqrt(r11)
			r8 = sqrt(K[10])
			r17 = r11
			r18 = (0.0 - r13)
			r13 = (r18 + r5)
			r18 = (r12 < 0.0)
			r5 = (r18 and 1.0 or 0.0)
			r18 = fma(r7, 2.0, 0)
			r7 = (r12 > 0.0)
			r12 = (r7 and 1.0 or 0.0)
			r7 = fma(r9, 2.0, 0.17453292012214661)
			K[16] = (r10 > 0.0)
			K[27] = (r8 > 0.0)
			r8 = (0.0 - r5)
			r5 = (r8 + r12)
			r8 = (r14 * 1)
			r14 = (r15 > 0.0)
			r15 = A.InitRotateAttr[1]
			r12 = A.InitRotateAttr[2]
			r10 = A.InitRotateAttr[3]
			r9 = (r13 * 0)
			K[25] = (r8 * D[3][2])
			r8 = (r5 * 0)
			r5 = (r6 * r9)
			r13 = (r16 * 0)
			r16 = A.ScaleAttr[4]
			r19 = fma(r5, (-2.0), r6)
			r5 = (r9 * r15)
			r9 = (r18 * r13)
			r6 = (r7 * r8)
			r20 = fma(r5, (-2.0), r15)
			r5 = fma(r9, (-2.0), r18)
			r9 = (r1 + D[2][4])
			r18 = fma(r6, (-2.0), r7)
			r6 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r21 = (r13 * r12)
			r13 = (r8 * r10)
			r8 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r24 = (r9 * r9)
			r25 = fma(r21, (-2.0), r12)
			r12 = (r24 * 0)
			r24 = fma(r13, (-2.0), r10)
			r10 = (r3 + (-0.5))
			r13 = (r12 * 0.5)
			r21 = (r13 * 0.05000000074505806)
			r13 = (r12 * 0.5)
			r26 = (r13 * 0)
			r13 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = (r12 * 0.5)
			r12 = (r4 * 0)
			r4 = fma(r9, r6, r12)
			r12 = fma(r10, 0, r20)
			r10 = fma(r2, 0, r25)
			r2 = fma(r9, r7, r21)
			r21 = fma(r9, r15, r26)
			r15 = fma(r19, r1, r12)
			r19 = fma(r5, r1, r10)
			r5 = fma(r4, r16, r8)
			r4 = fma(r2, r16, r22)
			r2 = fma(r13, 6.2831854820251465, r24)
			r13 = fma(r21, r16, r23)
			r21 = fma(r18, r1, r2)
			r1 = (r5 * D[6][1])
			r2 = cos(r21)
			r18 = sin(r21)
			r21 = cos(r15)
			r16 = (r5 * D[5][1])
			r23 = sin(r15)
			r15 = (r5 * D[4][1])
			r5 = sin(r19)
			r24 = fma(r4, D[6][2], r1)
			r1 = cos(r19)
			r19 = fma(r4, D[5][2], r16)
			if r14 then
				r16 = rsq(r11)
				r17 = r16
			end
			r16 = fma(r4, D[4][2], r15)
			r15 = fma(r13, D[6][3], r24)
			K[24] = (r2 * r21)
			K[23] = (r2 * r23)
			r24 = (r21 * r5)
			r4 = (r23 * r5)
			r11 = (r21 * r1)
			r21 = (r23 * r1)
			K[26] = (r2 * r1)
			K[18] = (r2 * r5)
			K[30] = fma(r18, r11, r4)
			K[9] = fma(r18, r4, r11)
			r4 = (0.0 - r24)
			K[8] = fma(r18, r21, r4)
			r4 = (0.0 - r21)
			K[12] = fma(r18, r24, r4)
			K[11] = (0.0 - r18)
			r18 = fma(r13, D[5][3], r19)
			r19 = fma(r13, D[4][3], r16)
			if K[16] then
				K[28] = rsq(K[15])
			end
			r13 = (r3 * 0)
			if K[27] then
				K[22] = rsq(K[10])
			end
			K[20] = fma(r13, (-2.0), 0)
			if r14 then
				r13 = (r17 * D[8][3])
				r3 = r13
			else
				r3 = 0
			end
			K[19] = r3
			if r14 then
				r3 = (r17 * D[9][3])
				r13 = r3
			else
				r13 = 0
			end
			K[21] = r13
			if r14 then
				r13 = (r17 * D[10][3])
				r17 = r13
			else
				r17 = 0
			end
			K[17] = r17
			if (not r14) then
				K[21] = 0
			end
			if (not r14) then
				K[19] = 0
			end
			if (not r14) then
				K[17] = 0
			end
			K[31] = (r19 + D[4][4])
			K[14] = (r18 + D[5][4])
			K[13] = (r15 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[29] * r7)
			r7 = (K[7] * r5)
			r5 = r6
			r9 = K[15]
			r10 = K[10]
			r11 = (K[25] * r8)
			r8 = (r7 * K[24])
			r12 = (r7 * K[11])
			r13 = (r7 * K[23])
			r14 = fma(r11, K[30], r8)
			r8 = fma(r11, K[26], r12)
			r12 = (0.0 * r7)
			r7 = fma(r11, K[8], r13)
			r13 = fma(K[12], r6, r14)
			r15 = r14
			r14 = r7
			if K[16] then
				r15 = K[28]
			end
			r16 = fma(0.0, r11, r12)
			r12 = fma(K[9], r6, r7)
			r7 = r15
			if K[27] then
				r14 = K[22]
			end
			r11 = fma(K[18], r6, r8)
			r8 = fma(0.0, r6, r16)
			r6 = K[20]
			r16 = r14
			if K[16] then
				r17 = (r15 * D[8][1])
				r5 = r17
			end
			r17 = r5
			if K[16] then
				r5 = (r15 * D[9][1])
				r9 = r5
			end
			r5 = r9
			if K[16] then
				r9 = (r15 * D[10][1])
				r7 = r9
			end
			r9 = r7
			if (not K[16]) then
				r17 = 0
			end
			r7 = (0.0 + r11)
			if (not K[16]) then
				r9 = 0
			end
			if (not K[16]) then
				r5 = 0
			end
			if K[27] then
				r11 = (r14 * D[8][2])
				r6 = r11
			end
			r11 = r6
			if K[27] then
				r6 = (r14 * D[9][2])
				r10 = r6
			end
			r6 = (0.0 + r13)
			r13 = r10
			if K[27] then
				r10 = (r14 * D[10][2])
				r16 = r10
			end
			r10 = r16
			if (not K[27]) then
				r11 = 0
			end
			r16 = (r7 * r17)
			if (not K[27]) then
				r13 = 0
			end
			r17 = (r7 * r5)
			r5 = (r7 * r9)
			if (not K[27]) then
				r10 = 0
			end
			r9 = fma(r6, r11, r16)
			r16 = fma(r6, r13, r17)
			r17 = fma(r6, r10, r5)
			r5 = (0.0 + r12)
			r12 = (r8 + 1.0)
			r8 = fma(r5, K[21], r16)
			r16 = fma(r5, K[19], r9)
			r9 = fma(r5, K[17], r17)
			r17 = fma(K[31], r12, r16)
			r16 = fma(K[14], r12, r8)
			r8 = fma(K[13], r12, r9)
			r9 = (r17 * W[0][1])
			r12 = (r17 * W[2][1])
			r5 = (r17 * W[1][1])
			r10 = fma(r16, W[0][2], r9)
			r9 = fma(r16, W[2][2], r12)
			r12 = fma(r16, W[1][2], r5)
			r5 = fma(r8, W[0][3], r10)
			r10 = (r17 * W[3][1])
			r6 = (r17 * W[9][1])
			r13 = (r17 * W[8][1])
			r11 = (r17 * W[11][1])
			r17 = fma(r8, W[1][3], r12)
			r12 = fma(r8, W[2][3], r9)
			r9 = (r5 + W[0][4])
			r5 = fma(r16, W[3][2], r10)
			r10 = fma(r16, W[9][2], r6)
			r6 = fma(r16, W[8][2], r13)
			r13 = fma(r16, W[11][2], r11)
			r16 = (r17 + W[1][4])
			r17 = (r12 + W[2][4])
			r12 = (r9 * W[7][1])
			r11 = fma(r8, W[3][3], r5)
			r5 = (r17 + 1)
			r17 = fma(r16, W[7][2], r12)
			r12 = (r9 * W[6][1])
			r9 = (r11 + W[3][4])
			r11 = fma(r5, W[7][3], r17)
			r17 = fma(r16, W[6][2], r12)
			r12 = fma(r8, W[9][3], r10)
			r10 = fma(r8, W[8][3], r6)
			r6 = fma(r9, W[7][4], r11)
			r11 = fma(r8, W[11][3], r13)
			r13 = (1.0 / r6)
			r6 = fma(r5, W[6][3], r17)
			r5 = fma(r9, W[6][4], r6)
			r9 = (r12 + W[9][4])
			r12 = (r5 * r13)
			r13 = (r10 + W[8][4])
			r10 = (r11 + W[11][4])
			r11 = (r12 * r10)
			r4 = r13
			r2 = r9
			r1 = r11
			r3 = r10
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

