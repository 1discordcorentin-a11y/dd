-- oink.industries
-- lua source: lua/zarev/vp/za0430/ew0430_charge__wind.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r2 = A.RandomAttr[2]
			r3 = A.RandomAttr[3]
			r4 = A.ScaleAttr[1]
			r5 = A.ScaleAttr[2]
			r6 = A.ScaleAttr[3]
			r7 = A.RandomAttr[1]
			r8 = (r2 * 2.0)
			r9 = (r3 * 2.0)
			r10 = floor(r8)
			r8 = floor(r9)
			r9 = (r5 * 1)
			r5 = (r2 + r3)
			r11 = (r7 + r2)
			r12 = (r7 * 2.0)
			r13 = (r7 + r3)
			r14 = floor(r12)
			K[7] = (r9 * D[3][3])
			r9 = (r10 < 0.0)
			r12 = (r9 and 1.0 or 0.0)
			r9 = fma(r11, 0.5, (-0.5))
			r11 = (r10 > 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = (r8 < 0.0)
			r15 = (r11 and 1.0 or 0.0)
			r11 = fma(r5, 0.5, (-0.5))
			r5 = (r8 > 0.0)
			r8 = (r5 and 1.0 or 0.0)
			r5 = fma(r13, 0.5, (-0.5))
			r13 = (0.0 - r12)
			r12 = (r13 + r10)
			r13 = mn(0.0, r7)
			r10 = (r9 * 0)
			r9 = (r6 * 1)
			r6 = (0.0 - r15)
			r15 = (r6 + r8)
			r8 = A.InitRotateAttr[1]
			r6 = A.InitRotateAttr[2]
			r16 = A.InitRotateAttr[3]
			r17 = (r12 * 0)
			r12 = (r13 + (-0.0))
			r13 = clamp(r12, 0.0, 1.0)
			r12 = (r14 < 0.0)
			r18 = (r12 and 1.0 or 0.0)
			r12 = (r14 > 0.0)
			r14 = (r12 and 1.0 or 0.0)
			r12 = fma(r10, 2.0, 0)
			r10 = (r11 * 0)
			r11 = (r13 + r4)
			r13 = (r5 * 0)
			r5 = (0.0 - r18)
			r18 = (r5 + r14)
			r5 = (r12 * r17)
			r14 = fma(r10, 2.0, 0)
			r10 = A.ScaleAttr[4]
			r4 = fma(r13, 2.0, 0)
			r13 = (r15 * 0)
			r15 = (r18 * 0)
			r18 = A.LocalVecAttr[1]
			r19 = A.LocalVecAttr[2]
			r20 = A.LocalVecAttr[3]
			r21 = fma(r5, (-2.0), r12)
			r12 = A.LocalPosAttr[1]
			r5 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r23 = (r1 + D[2][4])
			r24 = (r14 * r13)
			r25 = (r4 * r15)
			r26 = (r13 * r6)
			r13 = (r15 * r16)
			r15 = (r17 * r8)
			r17 = (r23 * r23)
			r27 = fma(r24, (-2.0), r14)
			r24 = fma(r25, (-2.0), r4)
			r25 = fma(r26, (-2.0), r6)
			r26 = fma(r13, (-2.0), r16)
			r16 = (r17 * 0)
			r17 = fma(r15, (-2.0), r8)
			r8 = (r7 + (-0.5))
			r7 = (r3 + (-0.5))
			r3 = (r2 + (-0.5))
			r2 = (r16 * 0.5)
			r15 = (r2 * 0)
			r2 = (r16 * 0.5)
			r13 = (r2 * (-1))
			r2 = (r16 * 0.5)
			r16 = (r2 * 0)
			r2 = fma(r3, 0, r25)
			r3 = fma(r8, 0, r17)
			r8 = fma(r7, 0, r26)
			r7 = fma(r23, r18, r15)
			r18 = (r11 * 1)
			r11 = fma(r23, r19, r13)
			r19 = fma(r27, r1, r2)
			r27 = fma(r21, r1, r3)
			r3 = fma(r24, r1, r8)
			r1 = fma(r23, r20, r16)
			r20 = fma(r7, r10, r12)
			K[8] = (r18 * D[3][2])
			r18 = fma(r11, r10, r5)
			K[11] = (r9 * D[3][4])
			r9 = (r20 * D[5][1])
			r11 = cos(r3)
			r5 = cos(r19)
			r7 = (r20 * D[6][1])
			r12 = sin(r3)
			r3 = cos(r27)
			r23 = (r20 * D[4][1])
			r20 = sin(r27)
			K[21] = sin(r19)
			r19 = fma(r18, D[5][2], r9)
			r9 = fma(r1, r10, r22)
			r10 = fma(r18, D[6][2], r7)
			r7 = fma(r18, D[4][2], r23)
			r18 = fma(r9, D[5][3], r19)
			K[13] = (r5 * r11)
			r19 = fma(r9, D[6][3], r10)
			r10 = (r11 * r3)
			r23 = (r11 * r20)
			r11 = (r12 * r20)
			r1 = (r12 * r3)
			K[9] = (r5 * r20)
			K[10] = (r5 * r12)
			K[12] = (r5 * r3)
			r5 = fma(r9, D[4][3], r7)
			K[16] = fma(K[21], r11, r10)
			r9 = (0.0 - r1)
			K[20] = fma(K[21], r23, r9)
			r9 = (0.0 - r23)
			K[18] = fma(K[21], r1, r9)
			K[19] = fma(K[21], r10, r11)
			K[15] = (r19 + D[6][4])
			K[17] = (r5 + D[4][4])
			K[14] = (r18 + D[5][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[7] * r8)
			r8 = (K[8] * r6)
			r6 = (K[11] * r7)
			r7 = (K[20] * r5)
			r9 = (K[16] * r5)
			r10 = (K[9] * r5)
			r5 = fma(K[13], r8, r7)
			r7 = fma(K[10], r8, r9)
			r9 = (0.0 - r8)
			r8 = fma(K[21], r9, r10)
			r10 = fma(K[19], r6, r5)
			r5 = fma(K[12], r6, r8)
			r8 = fma(K[18], r6, r7)
			r6 = (r10 * W[12][1])
			r7 = (r10 * W[14][1])
			r9 = (r10 * W[13][1])
			r10 = fma(r8, W[12][2], r6)
			r6 = fma(r8, W[14][2], r7)
			r7 = fma(r8, W[13][2], r9)
			r8 = fma(r5, W[12][3], r10)
			r10 = fma(r5, W[14][3], r6)
			r6 = fma(r5, W[13][3], r7)
			r5 = (r8 + W[12][4])
			r8 = (r10 + W[14][4])
			r10 = (r6 + W[13][4])
			r6 = (K[17] + r5)
			r5 = (K[15] + r8)
			r8 = (K[14] + r10)
			r10 = (r6 * W[9][1])
			r7 = (r6 * W[11][1])
			r9 = (r6 * W[10][1])
			r11 = (r6 * W[8][1])
			r6 = fma(r8, W[9][2], r10)
			r10 = fma(r8, W[11][2], r7)
			r7 = fma(r8, W[10][2], r9)
			r9 = fma(r8, W[8][2], r11)
			r8 = fma(r5, W[9][3], r6)
			r6 = fma(r5, W[11][3], r10)
			r10 = fma(r5, W[10][3], r7)
			r7 = fma(r5, W[8][3], r9)
			r5 = (r8 + W[9][4])
			r8 = (r6 + W[11][4])
			r6 = (r10 + W[10][4])
			r10 = (r7 + W[8][4])
			r3 = r10
			r2 = r5
			r1 = r6
			r4 = r8
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

