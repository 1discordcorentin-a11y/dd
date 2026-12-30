-- oink.industries
-- lua source: lua/zarev/vp/za0443/ew0443_bullet__base.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sqrt = H.sqrt
local tobit = H.tobit
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18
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
			r4 = A.ScaleAttr[1]
			r5 = A.ScaleAttr[2]
			r6 = A.ScaleAttr[3]
			r7 = A.ScaleAttr[4]
			r8 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r11 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r14 = (r3 * r3)
			r15 = mn(0.0, r2)
			r16 = (r14 * 0)
			r14 = (r5 * 1)
			r5 = (r15 + (-0.0))
			r15 = clamp(r5, 0.0, 1.0)
			r5 = (r16 * 0.5)
			r17 = (r5 * 0)
			r5 = (r16 * 0.5)
			r18 = (r5 * (-1))
			r5 = (r16 * 0.5)
			r16 = (r5 * 0)
			r5 = (r15 + r4)
			r15 = (r5 * 1)
			K[12] = (r15 * D[3][2])
			r15 = fma(r3, r8, r17)
			r8 = (r6 * 1)
			K[10] = (r14 * D[3][3])
			r14 = fma(r3, r9, r18)
			r18 = fma(r15, r7, r11)
			K[9] = (r8 * D[3][4])
			r8 = fma(r3, r10, r16)
			r10 = fma(r14, r7, r12)
			r14 = (r18 * D[4][1])
			r12 = fma(r8, r7, r13)
			r13 = (r18 * D[5][1])
			r8 = fma(r10, D[4][2], r14)
			r14 = (r18 * D[6][1])
			r18 = fma(r10, D[5][2], r13)
			r13 = fma(r12, D[4][3], r8)
			r8 = fma(r10, D[6][2], r14)
			r14 = fma(r12, D[5][3], r18)
			K[13] = (r13 + D[4][4])
			r13 = fma(r12, D[6][3], r8)
			K[18] = (r14 + D[5][4])
			K[15] = (r13 + D[6][4])
			r13 = A.RandomAttr[2]
			r14 = (r2 * 0)
			r8 = fma(r14, (-2.0), 0)
			r14 = (r13 * 0)
			r12 = fma(r14, (-2.0), 0)
			r14 = (r2 > 0.5)
			r18 = fma(r2, 0, 0.87999999523162842)
			r2 = (not r14)
			r14 = (true or r2)
			K[7] = (((r14 and tobit(-1) or 0)) ~= 0)
			r14 = fma(r13, 0, 0.87999999523162842)
			r2 = (r13 > 0.5)
			r13 = (not r2)
			r2 = (true or r13)
			K[8] = (((r2 and tobit(-1) or 0)) ~= 0)
			r2 = (0.0 - r8)
			r8 = fma(r1, 0, r2)
			r2 = fma(r1, 0, r12)
			K[14] = fma(1, 0, r8)
			K[16] = fma(r1, 0, r14)
			K[17] = fma(r1, 0, r18)
			r1 = fma(1, 0, r2)
			K[11] = (0.0 - r1)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
		r5 = 0
		r6 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r6 = 0
			r4 = 0
			r5 = 0
		else
			r7 = px
			r8 = py
			r9 = pz
			r10 = fma(0.5, 0, r7)
			r7 = fma(0.5, 0, r8)
			r8 = (K[12] * r10)
			r10 = (K[10] * r7)
			r7 = (r8 * W[12][1])
			r11 = (K[9] * r9)
			r9 = fma(r10, W[12][2], r7)
			r7 = (r8 * W[13][1])
			r12 = (r8 * W[14][1])
			r8 = fma(r11, W[12][3], r9)
			r9 = fma(r10, W[13][2], r7)
			r7 = fma(r10, W[14][2], r12)
			r10 = (r8 + W[12][4])
			r8 = fma(r11, W[13][3], r9)
			r9 = fma(r11, W[14][3], r7)
			r11 = (r8 + W[13][4])
			r8 = (K[13] + r10)
			r10 = (r9 + W[14][4])
			r9 = (K[18] + r11)
			r11 = (r8 * W[0][1])
			r7 = (r8 * W[1][1])
			r12 = (K[15] + r10)
			r10 = (r8 * W[2][1])
			r13 = fma(r9, W[0][2], r11)
			r11 = fma(r9, W[1][2], r7)
			r7 = (r8 * W[3][1])
			r14 = (r8 * W[11][1])
			r15 = (r8 * W[8][1])
			r16 = fma(r9, W[2][2], r10)
			r10 = fma(r12, W[0][3], r13)
			r13 = nx
			r17 = ny
			r18 = nz
			r19 = fma(r12, W[1][3], r11)
			r11 = fma(r9, W[3][2], r7)
			r7 = (r8 * W[9][1])
			r8 = fma(r9, W[11][2], r14)
			r14 = fma(r12, W[2][3], r16)
			r16 = (r10 + W[0][4])
			r10 = (r19 + W[1][4])
			r19 = fma(r12, W[3][3], r11)
			r11 = fma(r9, W[8][2], r15)
			r15 = (r14 + W[2][4])
			r14 = (r16 * W[7][1])
			r20 = (r16 * W[6][1])
			r21 = fma(r9, W[9][2], r7)
			r7 = (r19 + W[3][4])
			r19 = fma(r12, W[11][3], r8)
			r8 = (r15 + (-0.029999999329447746))
			r9 = fma(r10, W[7][2], r14)
			r14 = fma(r10, W[6][2], r20)
			r20 = fma(r8, W[7][3], r9)
			r9 = fma(r8, W[6][3], r14)
			r8 = (r17 * W[12][2])
			r14 = (r17 * W[13][2])
			r22 = (r17 * W[14][2])
			r17 = fma(r7, W[7][4], r20)
			r20 = fma(r7, W[6][4], r9)
			r7 = (1.0 / r17)
			r17 = fma(r13, W[12][1], r8)
			r8 = fma(r13, W[13][1], r14)
			r14 = fma(r13, W[14][1], r22)
			r22 = fma(r12, W[8][3], r11)
			r11 = fma(r12, W[9][3], r21)
			r12 = fma(r18, W[12][3], r17)
			r17 = fma(r18, W[13][3], r8)
			r8 = fma(r18, W[14][3], r14)
			r18 = (r22 + W[8][4])
			r22 = (r11 + W[9][4])
			r11 = (r20 * r7)
			r7 = (r19 + W[11][4])
			r19 = (0.0 + r12)
			r12 = (0.0 + r17)
			r17 = (0.0 + r8)
			r8 = (r11 * r7)
			r4 = r18
			r5 = r22
			r1 = r8
			r3 = r7
			r7 = (r19 * W[0][1])
			r8 = (r19 * W[1][1])
			r22 = fma(r12, W[0][2], r7)
			r7 = (r19 * W[2][1])
			r19 = fma(r12, W[1][2], r8)
			r8 = fma(r17, W[0][3], r22)
			r22 = fma(r12, W[2][2], r7)
			r12 = (r16 * r16)
			r7 = fma(r17, W[1][3], r19)
			r19 = fma(0.0, W[0][4], r8)
			r8 = fma(r10, r10, r12)
			r12 = fma(r17, W[2][3], r22)
			r22 = (r19 * r19)
			r17 = fma(0.0, W[1][4], r7)
			r7 = fma(0.0, W[2][4], r12)
			r12 = fma(r15, r15, r8)
			r8 = rsq(r12)
			r12 = fma(r17, r17, r22)
			r22 = fma(r7, r7, r12)
			r12 = rsq(r22)
			r22 = (r16 * r8)
			r16 = (r7 * r12)
			r7 = (r19 * r12)
			r19 = (r17 * r12)
			r17 = (r15 * r8)
			r15 = mx(r16, 0.20000000298023224)
			r16 = (r10 * r8)
			r10 = (r15 + (-0.0))
			r15 = clamp(r10, 0.0, 1.0)
			r10 = (r7 * r22)
			r8 = fma(r19, r16, r10)
			r10 = fma(r17, r15, r8)
			r8 = (r7 * r10)
			r7 = (r15 * r10)
			r15 = (r19 * r10)
			r19 = fma(r8, (-2.0), r22)
			r22 = fma(r15, (-2.0), r16)
			r16 = (0.0 + r19)
			r15 = (0.0 + r22)
			r8 = (r16 * r16)
			r16 = fma(r7, (-2.0), r17)
			r17 = fma(r15, r15, r8)
			r8 = (r16 + 1.0)
			r16 = fma(r8, r8, r17)
			r8 = sqrt(r16)
			r16 = (r8 * 2.0)
			r8 = (1.0 / r16)
			r16 = (0.0 - r8)
			r17 = fma(r22, r16, 0.5)
			r16 = fma(r19, r8, 0.5)
			r8 = r17
			if (not K[8]) then
				r19 = (0.0 - r17)
				r17 = (r19 + 1.0)
				r8 = r17
			end
			r17 = r16
			if (not K[7]) then
				r19 = (0.0 - r16)
				r16 = (r19 + 1.0)
				r17 = r16
			end
			r16 = fma(1, r8, (-0.5))
			r8 = fma(1, r17, (-0.5))
			r17 = fma(K[16], r16, K[11])
			r16 = fma(K[17], r8, K[14])
			r8 = (r16 + 0.5)
			r16 = (r17 + 0.5)
			r6 = r8
			r2 = r16
		end
	end
	return r4, r5, r1, r3, r6, r2
end
return {pre = pre, vert = vert}

