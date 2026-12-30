-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_bullet__bird_rim_2.lua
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
		r3 = r1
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
			r2 = A.RandomAttr[2]
			r5 = A.RandomAttr[3]
			r6 = (D[9][1] * D[9][1])
			r7 = (D[8][1] * D[8][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = (D[10][1] * D[10][1])
			r9 = fma(D[8][2], D[8][2], r7)
			r7 = fma(D[10][2], D[10][2], r6)
			r6 = (r4 + r2)
			r10 = (r2 + r5)
			r11 = (r4 + r5)
			r12 = fma(r6, 0.5, (-0.5))
			r6 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = (r12 * 0)
			r12 = (r6 * 0)
			r6 = A.ScaleAttr[1]
			r13 = A.ScaleAttr[2]
			r14 = A.ScaleAttr[3]
			r15 = fma(D[9][3], D[9][3], r8)
			r8 = (r2 * 2.0)
			r16 = fma(D[8][3], D[8][3], r9)
			r9 = floor(r8)
			r8 = (r10 * 0)
			r10 = (r5 + (-0.5))
			r17 = (r4 * 2.0)
			r18 = floor(r17)
			r17 = (r5 * 2.0)
			r5 = floor(r17)
			r17 = mn(0.0, r4)
			r19 = (r13 * 1)
			r13 = fma(D[10][3], D[10][3], r7)
			r7 = (r9 < 0.0)
			r20 = (r7 and 1.0 or 0.0)
			r7 = (r17 + (-0.0))
			r17 = clamp(r7, 0.0, 1.0)
			K[32] = (r19 * D[3][3])
			r19 = (r14 * 1)
			r14 = (r9 > 0.0)
			r9 = (r14 and 1.0 or 0.0)
			r14 = (r2 + (-0.5))
			r2 = (r18 < 0.0)
			r7 = (r2 and 1.0 or 0.0)
			r2 = (r17 + r6)
			r17 = (r18 > 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r20)
			r20 = (r17 + r9)
			r17 = r16
			r9 = r13
			r6 = r15
			K[30] = (r19 * D[3][4])
			r19 = fma(r11, 2.0, 0)
			r11 = fma(r12, 2.0, 0)
			r12 = sqrt(r16)
			r21 = fma(r8, 2.0, 0)
			r8 = (r5 < 0.0)
			r22 = (r8 and 1.0 or 0.0)
			r8 = (r5 > 0.0)
			r5 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r22)
			r22 = (r8 + r5)
			r5 = sqrt(r13)
			K[18] = (r12 > 0.0)
			r12 = (0.0 - r7)
			r7 = (r12 + r18)
			r12 = (r2 * 1)
			r2 = sqrt(r15)
			r18 = (r20 * 0)
			r20 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			K[29] = (r5 > 0.0)
			r5 = (r7 * 0)
			r7 = (r2 > 0.0)
			K[22] = (r12 * D[3][2])
			r12 = (r22 * 0)
			r22 = (r19 * r18)
			r2 = fma(r22, (-2.0), r19)
			r19 = (r11 * r12)
			r22 = (r21 * r5)
			r24 = (r18 * r20)
			r18 = (r1 + D[2][4])
			r25 = (r12 * r8)
			r12 = (r5 * r23)
			r5 = A.LocalVecAttr[1]
			r26 = A.LocalVecAttr[2]
			r27 = A.LocalVecAttr[3]
			r28 = fma(r19, (-2.0), r11)
			r19 = fma(r24, (-2.0), r20)
			r20 = fma(r22, (-2.0), r21)
			r22 = (r18 * r18)
			r21 = fma(r25, (-2.0), r8)
			r8 = (r22 * 0)
			r22 = fma(r12, (-2.0), r23)
			r12 = (r8 * 0.5)
			r23 = (r12 * (-1))
			r12 = (r8 * 0.5)
			r25 = (r12 * 0)
			r12 = (r4 + (-0.5))
			r4 = (r8 * 0.5)
			r8 = (r4 * 0)
			r4 = fma(r10, 0, r22)
			r10 = fma(r18, r5, r8)
			r5 = fma(r18, r26, r23)
			r23 = fma(r18, r27, r25)
			r27 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r18 = A.LocalPosAttr[3]
			r26 = fma(r20, r1, r4)
			r20 = A.ScaleAttr[4]
			r4 = fma(r12, 0, r19)
			r12 = fma(r14, 0, r21)
			r21 = fma(r2, r1, r4)
			r2 = fma(r28, r1, r12)
			r12 = fma(r23, r20, r18)
			if K[18] then
				r23 = rsq(r16)
				r17 = r23
			end
			r23 = fma(r10, r20, r27)
			r10 = r17
			if K[29] then
				r27 = rsq(r13)
				r9 = r27
			end
			r27 = cos(r26)
			r13 = sin(r21)
			r16 = sin(r26)
			r26 = cos(r21)
			r21 = sin(r2)
			r18 = cos(r2)
			r2 = fma(r5, r20, r25)
			r25 = (r23 * D[6][1])
			r5 = (r23 * D[5][1])
			r20 = (r23 * D[4][1])
			r23 = fma(r2, D[6][2], r25)
			r25 = fma(r2, D[5][2], r5)
			r5 = fma(r2, D[4][2], r20)
			K[27] = (r27 * r26)
			r20 = (r26 * r21)
			r2 = (r26 * r18)
			r26 = (r13 * r18)
			K[9] = (r27 * r18)
			K[12] = (0.0 - r16)
			r18 = (r13 * r21)
			K[11] = (r27 * r13)
			K[14] = (r27 * r21)
			r21 = (0.0 - r20)
			K[17] = fma(r16, r26, r21)
			r21 = (0.0 - r26)
			K[15] = fma(r16, r20, r21)
			K[21] = fma(r16, r2, r18)
			if r7 then
				r21 = rsq(r15)
				r3 = r21
			end
			r21 = fma(r12, D[6][3], r23)
			r23 = fma(r12, D[5][3], r25)
			r25 = fma(r12, D[4][3], r5)
			K[16] = fma(r16, r18, r2)
			r2 = r3
			if K[18] then
				r16 = (r17 * D[9][1])
				r6 = r16
			end
			K[7] = r6
			if (not K[18]) then
				K[7] = 0
			end
			if K[18] then
				K[8] = (r17 * D[10][1])
			end
			if K[18] then
				K[10] = (r17 * D[8][1])
			end
			if r7 then
				r17 = (r3 * D[8][2])
				r10 = r17
			end
			K[24] = r10
			if r7 then
				r10 = (r3 * D[10][2])
				r17 = r10
			else
				r17 = 0
			end
			K[13] = r17
			if r7 then
				r17 = (r3 * D[9][2])
				r2 = r17
			end
			K[31] = r2
			if (not r7) then
				K[31] = 0
			end
			if (not r7) then
				K[13] = 0
			end
			if K[29] then
				K[28] = (r9 * D[10][3])
			end
			if K[29] then
				r2 = (r9 * D[8][3])
				r17 = r2
			else
				r17 = 0
			end
			K[20] = r17
			if K[29] then
				r17 = (r9 * D[9][3])
				r9 = r17
			else
				r9 = 0
			end
			K[23] = r9
			if (not K[29]) then
				K[23] = 0
			end
			if (not K[29]) then
				K[20] = 0
			end
			if (not r7) then
				K[24] = 0
			end
			K[26] = (r21 + D[6][4])
			K[25] = (r23 + D[5][4])
			K[19] = (r25 + D[4][4])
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[32] * r5)
			r5 = (K[30] * r7)
			r7 = r5
			r9 = (K[22] * r8)
			r8 = r9
			r10 = (r6 * K[12])
			r11 = fma(r9, K[9], r10)
			r10 = (r6 * K[27])
			r12 = (r6 * K[11])
			r13 = (0.0 * r6)
			r6 = fma(K[14], r5, r11)
			r11 = fma(r9, K[21], r10)
			r10 = fma(r9, K[17], r12)
			r12 = fma(0.0, r9, r13)
			r13 = fma(K[15], r5, r11)
			r11 = (0.0 + r6)
			if K[18] then
				r8 = K[8]
			end
			r6 = r8
			if (not K[18]) then
				r6 = 0
			end
			r8 = fma(0.0, r5, r12)
			r12 = fma(K[16], r5, r10)
			if K[18] then
				r7 = K[10]
			end
			r10 = r7
			r7 = (0.0 + r13)
			r13 = (r11 * K[7])
			if (not K[18]) then
				r10 = 0
			end
			r5 = r10
			r9 = (r11 * r6)
			r6 = fma(r7, K[31], r13)
			r13 = (r11 * r10)
			if K[29] then
				r5 = K[28]
			end
			r11 = fma(r7, K[13], r9)
			r9 = r5
			if (not K[29]) then
				r9 = 0
			end
			r5 = (0.0 + r12)
			r12 = fma(r7, K[24], r13)
			r7 = fma(r5, r9, r11)
			r11 = fma(r5, K[23], r6)
			r6 = fma(r5, K[20], r12)
			r12 = (r8 + 1.0)
			r8 = fma(K[26], r12, r7)
			r7 = fma(K[25], r12, r11)
			r11 = fma(K[19], r12, r6)
			r12 = (r11 * W[10][1])
			r6 = (r11 * W[11][1])
			r5 = (r11 * W[9][1])
			r9 = (r11 * W[8][1])
			r11 = fma(r7, W[10][2], r12)
			r12 = fma(r7, W[11][2], r6)
			r6 = fma(r7, W[9][2], r5)
			r5 = fma(r7, W[8][2], r9)
			r7 = fma(r8, W[11][3], r12)
			r12 = fma(r8, W[10][3], r11)
			r11 = fma(r8, W[9][3], r6)
			r6 = fma(r8, W[8][3], r5)
			r5 = (r12 + W[10][4])
			r12 = (r11 + W[9][4])
			r11 = (r6 + W[8][4])
			r6 = (r7 + W[11][4])
			r4 = r11
			r2 = r12
			r1 = r5
			r3 = r6
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

