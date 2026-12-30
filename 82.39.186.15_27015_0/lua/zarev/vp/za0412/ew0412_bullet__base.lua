-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_bullet__base.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r3 = (r1 + D[2][4])
			r1 = A.ScaleAttr[1]
			r4 = A.ScaleAttr[2]
			r5 = A.ScaleAttr[3]
			r6 = A.ScaleAttr[4]
			r7 = mn(0.0, r2)
			r2 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r10 = (r3 * r3)
			r11 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r14 = (r7 + (-0.0))
			r7 = clamp(r14, 0.0, 1.0)
			r14 = (r10 * 0)
			r10 = (r7 + r1)
			r1 = (r14 * 0.5)
			r7 = (r1 * 0)
			r1 = (r14 * 0.5)
			r15 = (r1 * (-1))
			r1 = (r10 * 1)
			r10 = (r14 * 0.5)
			r14 = (r10 * 0)
			r10 = (r4 * 1)
			K[11] = (r1 * D[3][2])
			r1 = fma(r3, r2, r7)
			r7 = (r5 * 1)
			K[12] = (r10 * D[3][3])
			r10 = fma(r3, r8, r15)
			r15 = fma(r1, r6, r11)
			r11 = fma(r3, r9, r14)
			K[7] = (r7 * D[3][4])
			r7 = fma(r10, r6, r12)
			r12 = (r15 * D[4][1])
			r10 = fma(r11, r6, r13)
			r6 = fma(r7, D[4][2], r12)
			r12 = (r15 * D[6][1])
			r13 = (r15 * D[5][1])
			r15 = fma(r10, D[4][3], r6)
			r6 = fma(r7, D[6][2], r12)
			r12 = fma(r7, D[5][2], r13)
			K[8] = (r15 + D[4][4])
			r15 = fma(r10, D[5][3], r12)
			r12 = fma(r10, D[6][3], r6)
			K[10] = (r15 + D[5][4])
			K[9] = (r12 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r6 = (K[11] * r8)
			r8 = (K[12] * r5)
			r5 = (r6 * W[12][1])
			r9 = (K[7] * r7)
			r7 = (r6 * W[14][1])
			r10 = (r6 * W[13][1])
			r6 = fma(r8, W[12][2], r5)
			r5 = fma(r8, W[14][2], r7)
			r7 = fma(r8, W[13][2], r10)
			r10 = fma(r9, W[12][3], r6)
			r6 = fma(r9, W[13][3], r7)
			r7 = (r10 + W[12][4])
			r10 = fma(r9, W[14][3], r5)
			r5 = (r7 + K[8])
			r7 = (r6 + W[13][4])
			r6 = (r10 + W[14][4])
			r10 = (r7 + K[10])
			r7 = (r5 * W[0][1])
			r9 = (r5 * W[1][1])
			r8 = (r6 + K[9])
			r6 = (r5 * W[2][1])
			r11 = fma(r10, W[0][2], r7)
			r7 = fma(r10, W[1][2], r9)
			r9 = (r5 * W[3][1])
			r12 = (r5 * W[8][1])
			r13 = fma(r10, W[2][2], r6)
			r6 = fma(r8, W[0][3], r11)
			r11 = fma(r8, W[1][3], r7)
			r7 = (r5 * W[11][1])
			r14 = (r5 * W[9][1])
			r5 = fma(r8, W[2][3], r13)
			r13 = fma(r10, W[8][2], r12)
			r12 = (r6 + W[0][4])
			r6 = (r11 + W[1][4])
			r11 = fma(r10, W[3][2], r9)
			r9 = (r5 + W[2][4])
			r5 = (r12 * W[7][1])
			r15 = (r12 * W[6][1])
			r12 = fma(r8, W[3][3], r11)
			r11 = fma(r10, W[11][2], r7)
			r7 = (r9 + 0)
			r9 = fma(r6, W[7][2], r5)
			r5 = fma(r6, W[6][2], r15)
			r6 = (r12 + W[3][4])
			r12 = fma(r7, W[7][3], r9)
			r9 = fma(r7, W[6][3], r5)
			r5 = fma(r10, W[9][2], r14)
			r14 = fma(r6, W[7][4], r12)
			r12 = (1.0 / r14)
			r14 = fma(r6, W[6][4], r9)
			r6 = fma(r8, W[11][3], r11)
			r11 = fma(r8, W[8][3], r13)
			r13 = fma(r8, W[9][3], r5)
			r5 = (r6 + W[11][4])
			r6 = (r14 * r12)
			r12 = (r11 + W[8][4])
			r11 = (r13 + W[9][4])
			r13 = (r6 * r5)
			r3 = r12
			r4 = r11
			r1 = r13
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

