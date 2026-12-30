-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_end__base.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = (r3 >= 0)
			r2 = (r5 and 1.0 or 0.0)
			r5 = (r3 >= 0.11999999731779099)
			r6 = (r5 and 1.0 or 0.0)
			r5 = (r3 + 0)
			r7 = fma(r2, (-1), 1)
			r8 = fma(r2, (-1), 1)
			r9 = fma(r2, (-1), 1)
			r10 = (r3 + (-0.11999999731779099))
			r11 = (r3 >= 0.27000001072883606)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r6)
			r13 = fma(r2, r11, r2)
			r11 = fma(r5, 2.3333331470688141, 1)
			r2 = fma(r5, 2.3333331470688141, 1)
			r14 = fma(r5, 2.3333331470688141, 1)
			r5 = A.ScaleAttr[3]
			r15 = fma(0.79999996026357378, r10, 1.2799999713897705)
			r16 = (0.0 - r12)
			r17 = fma(r6, r16, r6)
			r6 = (r3 + (-0.27000001072883606))
			r16 = fma(r11, r13, r7)
			r7 = (r3 >= 0.51999998092651367)
			r11 = (r7 and 1.0 or 0.0)
			r7 = fma(0.79999996026357378, r10, 1.2799999713897705)
			r18 = fma(r2, r13, r8)
			r8 = A.ScaleAttr[4]
			r2 = fma(0.79999996026357378, r10, 1.2799999713897705)
			r10 = A.ScaleAttr[2]
			r19 = fma(r15, r17, r16)
			r15 = fma(r6, 0.24000027656558473, 1.3999999761581421)
			r16 = (0.0 - r11)
			r20 = fma(r12, r16, r12)
			r12 = (r3 >= 1)
			r16 = (r12 and 1.0 or 0.0)
			r12 = fma(r14, r13, r9)
			r14 = (r3 + (-0.51999998092651367))
			r3 = fma(r7, r17, r18)
			r18 = fma(r6, 0.24000027656558473, 1.3999999761581421)
			r7 = fma(r6, 0.24000027656558473, 1.3999999761581421)
			r6 = fma(r15, r20, r19)
			r19 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r13 = fma(r2, r17, r12)
			r2 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r21 = (0.0 - r16)
			r22 = fma(r11, r21, r11)
			r11 = fma(0.083333250549107771, r14, 1.4600000381469727)
			r21 = (r1 + D[2][4])
			r1 = fma(0.083333250549107771, r14, 1.4600000381469727)
			r23 = fma(0.083333250549107771, r14, 1.4600000381469727)
			r14 = fma(r18, r20, r3)
			r18 = fma(r7, r20, r13)
			r13 = fma(r11, r22, r6)
			r6 = (r21 * r21)
			r11 = fma(r1, r22, r14)
			r1 = fma(r23, r22, r18)
			r22 = fma(r16, 1.5, r13)
			r13 = (r6 * 0)
			r6 = fma(r16, 1.5, r11)
			r11 = (r4 * r22)
			r4 = (r13 * 0.5)
			r22 = (r4 * 0)
			r4 = (r13 * 0.5)
			r23 = (r4 * (-1))
			r4 = (r13 * 0.5)
			r13 = (r4 * 0)
			r4 = fma(r16, 1.5, r1)
			r16 = (r6 * r10)
			r6 = fma(r21, r19, r22)
			K[8] = (r11 * D[3][2])
			r11 = (r4 * r5)
			K[10] = (r16 * D[3][3])
			r16 = fma(r21, r15, r23)
			r23 = fma(r6, r8, r2)
			r6 = fma(r21, r9, r13)
			K[7] = (r11 * D[3][4])
			r11 = fma(r16, r8, r17)
			r16 = (r23 * D[4][1])
			r17 = fma(r6, r8, r12)
			r8 = (r23 * D[5][1])
			r12 = fma(r11, D[4][2], r16)
			r16 = (r23 * D[6][1])
			r23 = fma(r11, D[5][2], r8)
			r8 = fma(r17, D[4][3], r12)
			r12 = fma(r11, D[6][2], r16)
			r16 = fma(r17, D[5][3], r23)
			K[11] = (r8 + D[4][4])
			r8 = fma(r17, D[6][3], r12)
			K[12] = (r16 + D[5][4])
			K[9] = (r8 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r8)
			r8 = (K[10] * r5)
			r5 = (r6 * W[12][1])
			r9 = (K[7] * r7)
			r7 = (r6 * W[13][1])
			r10 = fma(r8, W[12][2], r5)
			r5 = (r6 * W[14][1])
			r6 = fma(r8, W[13][2], r7)
			r7 = fma(r9, W[12][3], r10)
			r10 = fma(r8, W[14][2], r5)
			r5 = fma(r9, W[13][3], r6)
			r6 = (r7 + W[12][4])
			r7 = fma(r9, W[14][3], r10)
			r9 = (r5 + W[13][4])
			r5 = (r6 + K[11])
			r6 = (r7 + W[14][4])
			r7 = (r9 + K[12])
			r9 = (r5 * W[0][1])
			r10 = (r5 * W[1][1])
			r8 = (r6 + K[9])
			r6 = (r5 * W[2][1])
			r11 = (r5 * W[9][1])
			r12 = fma(r7, W[0][2], r9)
			r9 = fma(r7, W[1][2], r10)
			r10 = (r5 * W[3][1])
			r13 = fma(r7, W[2][2], r6)
			r6 = fma(r7, W[9][2], r11)
			r11 = fma(r8, W[0][3], r12)
			r12 = fma(r8, W[1][3], r9)
			r9 = fma(r7, W[3][2], r10)
			r10 = fma(r8, W[2][3], r13)
			r13 = fma(r8, W[9][3], r6)
			r6 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = fma(r8, W[3][3], r9)
			r9 = (r10 + W[2][4])
			r10 = (r6 * W[7][1])
			r14 = (r6 * W[6][1])
			r6 = (r12 + W[3][4])
			r12 = (r9 + 0)
			r9 = fma(r11, W[7][2], r10)
			r10 = fma(r11, W[6][2], r14)
			r11 = (r5 * W[11][1])
			r14 = (r5 * W[8][1])
			r5 = fma(r12, W[7][3], r9)
			r9 = fma(r12, W[6][3], r10)
			r10 = fma(r7, W[11][2], r11)
			r11 = fma(r7, W[8][2], r14)
			r7 = (r13 + W[9][4])
			r13 = fma(r6, W[7][4], r5)
			r5 = fma(r6, W[6][4], r9)
			r6 = (1.0 / r13)
			r13 = fma(r8, W[11][3], r10)
			r10 = fma(r8, W[8][3], r11)
			r11 = (r13 + W[11][4])
			r13 = (r10 + W[8][4])
			r10 = (r5 * r6)
			r5 = (r10 * r11)
			r3 = r13
			r4 = r7
			r1 = r5
			r2 = r11
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

