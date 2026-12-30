-- oink.industries
-- lua source: lua/zarev/vp/za0430/ew0430_bullet__core_01.lua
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
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[9][2], D[9][2], r5)
			r5 = (D[8][1] * D[8][1])
			r7 = (D[10][1] * D[10][1])
			r8 = fma(D[8][2], D[8][2], r5)
			r5 = (r2 + r3)
			r9 = fma(D[10][2], D[10][2], r7)
			r7 = (r3 + r4)
			r10 = (r2 + r4)
			r11 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = (r2 * 2.0)
			r12 = floor(r10)
			r10 = fma(D[10][3], D[10][3], r9)
			r9 = A.ScaleAttr[1]
			r13 = A.ScaleAttr[2]
			r14 = A.ScaleAttr[3]
			r15 = fma(D[9][3], D[9][3], r6)
			r6 = fma(D[8][3], D[8][3], r8)
			r8 = (r5 * 0)
			r5 = (r7 * 0)
			r7 = (r4 * 2.0)
			r16 = floor(r7)
			r7 = (r3 * 2.0)
			r17 = floor(r7)
			r7 = (r14 * 1)
			r14 = (r11 * 0)
			r11 = mn(0.0, r2)
			r18 = (r12 > 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = (r2 + (-0.5))
			r2 = (r13 * 1)
			r13 = (r12 < 0.0)
			r12 = (r13 and 1.0 or 0.0)
			r13 = (r11 + (-0.0))
			r11 = clamp(r13, 0.0, 1.0)
			K[15] = (r2 * D[3][3])
			K[30] = (r7 * D[3][4])
			r7 = r6
			r2 = r15
			r13 = r10
			r20 = (r17 > 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r11 + r9)
			r9 = (r17 < 0.0)
			r17 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r12)
			r12 = (r19 + r9)
			r9 = (0.0 - r17)
			r17 = (r21 + r9)
			r9 = sqrt(r10)
			r21 = (r16 > 0.0)
			r19 = (r21 and 1.0 or 0.0)
			r21 = (r16 < 0.0)
			r16 = (r21 and 1.0 or 0.0)
			r21 = fma(r8, 2.0, 0)
			r8 = fma(r5, 2.0, 0)
			r5 = (0.0 - r16)
			r16 = (r19 + r5)
			r19 = fma(r14, 2.0, 0)
			r14 = sqrt(r15)
			r5 = (r17 * 0)
			r17 = sqrt(r6)
			K[27] = (r9 > 0.0)
			r9 = (r16 * 0)
			r16 = (r14 > 0.0)
			r14 = A.InitRotateAttr[1]
			r11 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r23 = (r17 > 0.0)
			r17 = (r20 * 1)
			r20 = (r12 * 0)
			r12 = (r19 * r5)
			r24 = (r21 * r9)
			K[19] = (r17 * D[3][2])
			r17 = (r8 * r20)
			r25 = (r5 * r14)
			r5 = fma(r12, (-2.0), r19)
			r19 = fma(r17, (-2.0), r8)
			r8 = fma(r25, (-2.0), r14)
			r14 = (r20 * r22)
			r20 = (r1 + D[2][4])
			r25 = (r9 * r11)
			r9 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r26 = fma(r24, (-2.0), r21)
			r21 = fma(r14, (-2.0), r22)
			r22 = (r20 * r20)
			r14 = fma(r25, (-2.0), r11)
			r11 = (r22 * 0)
			r22 = (r4 + (-0.5))
			r4 = (r3 + (-0.5))
			r3 = (r11 * 0.5)
			r25 = (r3 * 0)
			r3 = (r11 * 0.5)
			r24 = (r3 * (-1))
			r3 = (r11 * 0.5)
			r11 = (r3 * 0)
			r3 = fma(r4, 0, r14)
			r4 = fma(r20, r9, r25)
			r25 = fma(r20, r17, r24)
			r24 = fma(r20, r12, r11)
			r11 = A.ScaleAttr[4]
			r20 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r9 = fma(r22, 0, r21)
			r22 = fma(r18, 0, r8)
			r8 = fma(r26, r1, r3)
			r26 = fma(r5, r1, r22)
			r5 = fma(r19, r1, r9)
			r19 = fma(r25, r11, r12)
			if r23 then
				r25 = rsq(r6)
				r7 = r25
			end
			r25 = r7
			if r16 then
				r6 = rsq(r15)
				r2 = r6
			end
			r6 = fma(r4, r11, r20)
			r4 = cos(r8)
			K[12] = sin(r8)
			r8 = sin(r5)
			r20 = fma(r24, r11, r17)
			r11 = sin(r26)
			r17 = cos(r26)
			r26 = (r6 * D[6][1])
			r24 = cos(r5)
			r5 = (r6 * D[4][1])
			r15 = (r6 * D[5][1])
			r6 = r2
			if K[27] then
				r12 = rsq(r10)
				r13 = r12
			end
			r12 = fma(r19, D[6][2], r26)
			r26 = fma(r19, D[4][2], r5)
			r5 = fma(r19, D[5][2], r15)
			r19 = (r8 * r11)
			r15 = (r8 * r17)
			K[11] = (r8 * r4)
			r8 = (r24 * r17)
			r10 = (r24 * r11)
			K[9] = (r24 * r4)
			K[13] = (r11 * r4)
			K[14] = (r17 * r4)
			r4 = fma(r20, D[6][3], r12)
			r12 = fma(r20, D[4][3], r26)
			r26 = fma(r20, D[5][3], r5)
			K[20] = fma(K[12], r19, r8)
			K[18] = fma(K[12], r8, r19)
			r8 = (0.0 - r15)
			K[21] = fma(K[12], r10, r8)
			r8 = (0.0 - r10)
			K[28] = fma(K[12], r15, r8)
			r15 = K[28]
			if r23 then
				r8 = (r7 * D[9][1])
				r10 = r8
			else
				r10 = 0
			end
			K[29] = r10
			if (not r23) then
				K[29] = 0
			end
			if r23 then
				r10 = (r7 * D[8][1])
				r8 = r10
			else
				r8 = 0
			end
			K[10] = r8
			if (not r23) then
				K[10] = 0
			end
			if r16 then
				r8 = (r2 * D[9][2])
				r10 = r8
			else
				r10 = 1.4012984643248171e-45
			end
			K[31] = r10
			if (not r16) then
				K[31] = 0
			end
			if r23 then
				r10 = (r7 * D[10][1])
				r7 = r10
			else
				r7 = 0
			end
			K[16] = r7
			if (not r23) then
				K[16] = 0
			end
			if r16 then
				r23 = (r2 * D[8][2])
				r7 = r23
			else
				r7 = 0
			end
			K[17] = r7
			if (not r16) then
				K[17] = 0
			end
			if r16 then
				r7 = (r2 * D[10][2])
				r6 = r7
			end
			K[23] = r6
			if (not r16) then
				K[23] = 0
			end
			if K[27] then
				K[25] = (r13 * D[10][3])
			end
			if K[27] then
				r16 = (r13 * D[9][3])
				r15 = r16
			end
			K[24] = r15
			if K[27] then
				r15 = (r13 * D[8][3])
				r25 = r15
			end
			K[26] = r25
			if (not K[27]) then
				K[26] = 0
			end
			if (not K[27]) then
				K[24] = 0
			end
			K[8] = (r26 + D[5][4])
			K[22] = (r12 + D[4][4])
			K[7] = (r4 + D[6][4])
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
			r5 = (K[30] * r7)
			r7 = (K[19] * r8)
			r8 = (r6 * K[13])
			r9 = (r6 * K[20])
			r10 = (r6 * K[21])
			r11 = (0.0 - r7)
			r12 = fma(K[12], r11, r8)
			r8 = (0.0 * r6)
			r6 = fma(r7, K[11], r9)
			r9 = fma(r7, K[9], r10)
			r10 = fma(0.0, r7, r8)
			r8 = fma(K[14], r5, r12)
			r12 = fma(K[18], r5, r9)
			r9 = fma(K[28], r5, r6)
			r6 = (0.0 + r12)
			r12 = fma(0.0, r5, r10)
			r10 = (0.0 + r9)
			r9 = r10
			r5 = (r6 * K[29])
			r7 = (r6 * K[10])
			r11 = fma(r10, K[31], r5)
			r5 = (r6 * K[16])
			r6 = fma(r10, K[17], r7)
			r7 = fma(r10, K[23], r5)
			if K[27] then
				r9 = K[25]
			end
			r10 = (0.0 + r8)
			r8 = r9
			if (not K[27]) then
				r8 = 0
			end
			r9 = fma(r10, r8, r7)
			r7 = fma(r10, K[26], r6)
			r6 = fma(r10, K[24], r11)
			r11 = (r12 + 1.0)
			r12 = fma(K[8], r11, r6)
			r6 = fma(K[22], r11, r7)
			r7 = fma(K[7], r11, r9)
			r9 = (r6 * W[11][1])
			r11 = (r6 * W[10][1])
			r10 = (r6 * W[9][1])
			r8 = (r6 * W[8][1])
			r6 = fma(r12, W[11][2], r9)
			r9 = fma(r12, W[10][2], r11)
			r11 = fma(r12, W[9][2], r10)
			r10 = fma(r12, W[8][2], r8)
			r12 = fma(r7, W[11][3], r6)
			r6 = fma(r7, W[9][3], r11)
			r11 = fma(r7, W[8][3], r10)
			r10 = fma(r7, W[10][3], r9)
			r7 = (r12 + W[11][4])
			r12 = (r10 + W[10][4])
			r10 = (r6 + W[9][4])
			r6 = (r11 + W[8][4])
			r3 = r6
			r2 = r10
			r1 = r12
			r4 = r7
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

