-- oink.industries
-- lua source: lua/zarev/vp/za0059/ew0059_blizzard__f_ice.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r7 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r4)
			r8 = sqrt(r5)
			r9 = sqrt(r7)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			r9 = mn(0.0, r6)
			if r10 then
				r12 = rsq(r4)
				r4 = r12
			else
				r4 = 0
			end
			r12 = r4
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r4 = rsq(r5)
				r5 = r4
			else
				r5 = 0
			end
			r4 = r5
			if r8 then
				r5 = rsq(r7)
				r7 = r5
			else
				r7 = 0
			end
			r5 = r7
			r7 = (r9 + (-0.0))
			r9 = clamp(r7, 0.0, 1.0)
			if (not r11) then
				r4 = 0
			end
			K[10] = r4
			if (not r8) then
				r5 = 0
			end
			K[9] = r5
			r7 = (r9 + r2)
			if r10 then
				r2 = (r12 * D[8][1])
				K[29] = r2
			else
				K[29] = 0
			end
			if r10 then
				r2 = (r12 * D[9][1])
				K[8] = r2
			else
				K[8] = 0
			end
			if r11 then
				r2 = (r4 * D[8][2])
				K[23] = r2
			else
				K[23] = 0
			end
			if r11 then
				r2 = (r4 * D[9][2])
				K[22] = r2
			else
				K[22] = 0
			end
			if r8 then
				r2 = (r5 * D[8][3])
				r9 = r2
			else
				r9 = 0
			end
			K[25] = r9
			if r8 then
				r9 = (r5 * D[9][3])
				K[24] = r9
			else
				K[24] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r4 * D[10][2])
				K[10] = r11
			end
			if r8 then
				r11 = (r5 * D[10][3])
				K[9] = r11
			end
			if (not r8) then
				K[25] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = (r6 * 2.0)
			r11 = floor(r8)
			r8 = A.RandomAttr[2]
			r5 = A.RandomAttr[3]
			r4 = (r11 < 0.0)
			r10 = (r4 and 1.0 or 0.0)
			r4 = (r8 * 2.0)
			r12 = floor(r4)
			r4 = (r5 * 2.0)
			r9 = floor(r4)
			r4 = (r3 + 0)
			r2 = (r11 > 0.0)
			r11 = (r2 and 1.0 or 0.0)
			r2 = (r12 < 0.0)
			r13 = (r2 and 1.0 or 0.0)
			r2 = (0.0 - r10)
			r10 = (r2 + r11)
			r11 = (r9 < 0.0)
			r2 = (r11 and 1.0 or 0.0)
			r11 = fma(r4, 19.600000089406965, 0)
			r14 = (r9 > 0.0)
			r9 = (r14 and 1.0 or 0.0)
			r14 = fma(r4, 19.600000089406965, 0)
			r15 = (r12 > 0.0)
			r12 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.05000000074505806))
			r16 = fma(r4, 19.600000089406965, 0)
			r4 = (r6 + r8)
			r17 = (0.0 - r2)
			r2 = (r17 + r9)
			r17 = (r3 >= 0)
			r9 = (r17 and 1.0 or 0.0)
			r17 = fma(r15, 0.021052611518104305, 0.98000001907348633)
			r18 = fma(r15, 0.021052611518104305, 0.98000001907348633)
			r19 = fma(r15, 0.021052611518104305, 0.98000001907348633)
			r15 = (0.0 - r13)
			r13 = (r15 + r12)
			r12 = (r3 >= 0.05000000074505806)
			r15 = (r12 and 1.0 or 0.0)
			r12 = (r6 + r5)
			r20 = fma(r9, 0, 0)
			r21 = fma(r9, 0, 0)
			r22 = fma(r9, 0, 0)
			r23 = fma(r4, 0.5, (-0.5))
			r4 = (0.0 - r15)
			r24 = fma(r9, r4, r9)
			r9 = fma(r12, 0.5, (-0.5))
			r12 = (r8 + r5)
			r4 = (r13 * 0)
			r13 = (r23 * 0)
			r23 = fma(r14, r24, r22)
			r14 = (r9 * 0)
			r9 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, r24, r20)
			r20 = fma(r16, r24, r21)
			r16 = (r2 * 0)
			r2 = (r26 * 0)
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = fma(r13, 2.0, 0)
			r13 = fma(r14, 2.0, 0)
			r14 = fma(r2, 2.0, 0)
			r2 = (0.0 - r3)
			r21 = fma(r15, r2, r15)
			r15 = (r10 * 0)
			r10 = (r26 * r4)
			r2 = (r14 * r16)
			r24 = fma(r17, r21, r23)
			r23 = A.ScaleAttr[2]
			r17 = fma(r18, r21, r12)
			r18 = (r4 * r9)
			r4 = (r16 * r22)
			r16 = (r15 * r25)
			r12 = fma(r10, (-2.0), r26)
			r26 = fma(r2, (-2.0), r14)
			r14 = fma(r18, (-2.0), r9)
			r9 = fma(r19, r21, r20)
			r21 = (r6 + (-0.5))
			r6 = fma(r4, (-2.0), r22)
			r4 = fma(r16, (-2.0), r25)
			r25 = (r13 * r15)
			r15 = (r5 + (-0.5))
			r5 = (r8 + (-0.5))
			r8 = fma(r21, 0, r14)
			r14 = fma(r25, (-2.0), r13)
			r25 = A.ScaleAttr[3]
			r13 = fma(r15, 0, r4)
			r4 = A.ScaleAttr[4]
			r15 = fma(r5, 0, r6)
			r5 = fma(r3, 1, r17)
			r17 = (r1 + D[2][4])
			r6 = fma(r3, 1, r24)
			r24 = fma(r3, 1, r9)
			r3 = fma(r14, r1, r13)
			r13 = A.LocalVecAttr[1]
			r14 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r21 = fma(r12, r1, r8)
			r8 = (r5 * r23)
			r23 = fma(r26, r1, r15)
			r26 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			r5 = (r17 * r17)
			r12 = sin(r3)
			K[15] = (r8 * D[3][3])
			r8 = cos(r21)
			r16 = sin(r21)
			r21 = (r5 * 0)
			r5 = cos(r3)
			r3 = (r7 * r6)
			r7 = cos(r23)
			r6 = sin(r23)
			r23 = (r24 * r25)
			r24 = (r21 * 0.5)
			r25 = (r24 * (-1))
			r24 = (r21 * 0.5)
			r22 = (r24 * 0)
			K[11] = (r3 * D[3][2])
			r3 = (r21 * 0.5)
			r21 = (r3 * 0)
			r3 = fma(r17, r13, r21)
			K[17] = (r23 * D[3][4])
			K[18] = (0.0 - r12)
			K[14] = (r5 * r7)
			K[16] = (r5 * r8)
			r23 = (r8 * r7)
			r13 = (r16 * r6)
			r21 = (r8 * r6)
			r8 = (r16 * r7)
			K[21] = fma(r12, r23, r13)
			K[20] = (r5 * r6)
			K[7] = (r5 * r16)
			r16 = fma(r17, r14, r25)
			r25 = fma(r3, r4, r26)
			r3 = (0.0 - r8)
			K[28] = fma(r12, r21, r3)
			r3 = (0.0 - r21)
			K[30] = fma(r12, r8, r3)
			r3 = fma(r17, r9, r22)
			K[13] = fma(r12, r13, r23)
			r13 = fma(r16, r4, r15)
			r16 = (r25 * D[4][1])
			r15 = (r25 * D[6][1])
			r12 = fma(r3, r4, r1)
			r1 = (r25 * D[5][1])
			r25 = fma(r13, D[4][2], r16)
			r16 = fma(r13, D[5][2], r1)
			r1 = fma(r12, D[4][3], r25)
			r25 = fma(r13, D[6][2], r15)
			r15 = fma(r12, D[5][3], r16)
			K[26] = (r1 + D[4][4])
			r1 = fma(r12, D[6][3], r25)
			K[19] = (r15 + D[5][4])
			K[12] = (r1 + D[6][4])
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[15] * r8)
			r8 = (K[11] * r6)
			r6 = (r5 * K[18])
			r9 = (K[17] * r7)
			r7 = fma(r8, K[14], r6)
			r6 = (r5 * K[16])
			r10 = fma(r8, K[21], r6)
			r6 = fma(K[20], r9, r7)
			r7 = (r5 * K[7])
			r11 = fma(K[28], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[30], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[29])
			r12 = fma(0.0, r8, r6)
			r8 = fma(K[13], r9, r5)
			r5 = fma(r7, K[23], r11)
			r11 = (r10 * K[8])
			r6 = fma(0.0, r9, r12)
			r12 = (0.0 + r8)
			r8 = (r10 * K[27])
			r10 = fma(r7, K[22], r11)
			r11 = fma(r12, K[25], r5)
			r5 = (r6 + 1.0)
			r6 = fma(r7, K[10], r8)
			r8 = fma(r12, K[24], r10)
			r10 = fma(K[26], r5, r11)
			r11 = fma(r12, K[9], r6)
			r6 = fma(K[19], r5, r8)
			r8 = (r10 * W[11][1])
			r12 = (r10 * W[10][1])
			r7 = (r10 * W[9][1])
			r9 = (r10 * W[8][1])
			r10 = fma(K[12], r5, r11)
			r5 = fma(r6, W[11][2], r8)
			r8 = fma(r6, W[10][2], r12)
			r12 = fma(r6, W[9][2], r7)
			r7 = fma(r6, W[8][2], r9)
			r9 = fma(r10, W[11][3], r5)
			r5 = fma(r10, W[10][3], r8)
			r8 = fma(r10, W[9][3], r12)
			r12 = fma(r10, W[8][3], r7)
			r7 = (r9 + W[11][4])
			r9 = (r5 + W[10][4])
			r5 = (r8 + W[9][4])
			r8 = (r12 + W[8][4])
			r4 = r8
			r2 = r5
			r1 = r9
			r3 = r7
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

