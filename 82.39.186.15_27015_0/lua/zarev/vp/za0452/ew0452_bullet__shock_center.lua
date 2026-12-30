-- oink.industries
-- lua source: lua/zarev/vp/za0452/ew0452_bullet__shock_center.lua
local H = ...
local band = H.band
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21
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
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r8 = (r1 < 0.0010000000474974513)
			r9 = (r7 * r7)
			r10 = (r1 * r1)
			r11 = (r9 * 0)
			r9 = (r10 * 0)
			r10 = (r11 * 0.5)
			r12 = (r10 * 0)
			r10 = (r11 * 0.5)
			r13 = (r10 * (-1))
			r10 = (r11 * 0.5)
			r11 = (r10 * 0)
			r10 = fma(r7, r2, r12)
			r12 = fma(r7, r5, r13)
			r13 = fma(r7, r6, r11)
			r7 = (r9 * 0.5)
			r11 = (r7 * (-1))
			r7 = (r9 * 0.5)
			r14 = (r7 * 0)
			r7 = (r9 * 0.5)
			r9 = (r7 * 0)
			r7 = fma(r1, r5, r11)
			r11 = fma(r1, r6, r14)
			r14 = fma(r1, r2, r9)
			r1 = r14
			r14 = r7
			r7 = r11
			if r8 then
				r8 = (r2 * r2)
				r11 = fma(r5, r5, r8)
				r8 = fma(r6, r6, r11)
				r11 = rsq(r8)
				r8 = (r11 * r2)
				r2 = (r11 * r5)
				r5 = (r11 * r6)
				r6 = fma(r8, (-0.0010000000474974513), r10)
				r8 = fma(r2, (-0.0010000000474974513), r12)
				r2 = fma(r5, (-0.0010000000474974513), r13)
				r1 = r6
				r14 = r8
				r7 = r2
			end
			r2 = (0.0 - r1)
			r1 = (r10 + r2)
			r2 = (0.0 - r14)
			r14 = (r12 + r2)
			r2 = (0.0 - r7)
			r7 = (r13 + r2)
			r2 = (r1 * D[4][1])
			r8 = (r1 * D[5][1])
			r6 = (r1 * D[6][1])
			r1 = fma(r14, D[4][2], r2)
			r2 = fma(r14, D[5][2], r8)
			r8 = fma(r14, D[6][2], r6)
			r6 = fma(r7, D[4][3], r1)
			r1 = fma(r7, D[5][3], r2)
			r2 = fma(r7, D[6][3], r8)
			r7 = (0.0 + r6)
			r6 = (0.0 + r1)
			r1 = (0.0 + r2)
			r2 = (r7 * r7)
			r8 = fma(r6, r6, r2)
			r2 = fma(r1, r1, r8)
			r8 = sqrt(r2)
			r2 = (r8 < 0.0010000000474974513)
			r8 = r7
			r7 = r6
			r6 = r1
			if r2 then
				r2 = (r10 * D[6][1])
				r1 = (r10 * D[5][1])
				r14 = (r10 * D[4][1])
				r5 = fma(r12, D[6][2], r2)
				r2 = fma(r12, D[5][2], r1)
				r1 = fma(r12, D[4][2], r14)
				r14 = fma(r13, D[6][3], r5)
				r5 = fma(r13, D[5][3], r2)
				r2 = fma(r13, D[4][3], r1)
				r1 = (0.0 + r14)
				r14 = (0.0 + r5)
				r5 = (0.0 + r2)
				r8 = r5
				r7 = r14
				r6 = r1
			end
			r1 = (r8 * r8)
			r14 = A.ScaleAttr[2]
			r5 = (r3 >= 0)
			r2 = (r5 and 1.0 or 0.0)
			r5 = fma(r7, r7, r1)
			r1 = (r3 >= 0.33000001311302185)
			r11 = (r1 and 1.0 or 0.0)
			r1 = fma(r6, r6, r5)
			r5 = rsq(r1)
			r1 = (r3 + 0)
			r9 = fma(r2, (-0.98000001907348633), 0.98000001907348633)
			r15 = fma(r2, (-0.98000001907348633), 0.98000001907348633)
			r16 = (0.0 - r11)
			r17 = fma(r2, r16, r2)
			r2 = fma(9.8181807344610483, r1, 0.98000001907348633)
			r16 = (r3 >= 1)
			r18 = (r16 and 1.0 or 0.0)
			r16 = (r3 + (-0.33000001311302185))
			r3 = fma(4.9696963676298749, r1, 0.98000001907348633)
			K[9] = (r5 * r7)
			r7 = A.ScaleAttr[4]
			r1 = fma(r2, r17, r15)
			r2 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r19 = A.LocalPosAttr[3]
			K[12] = (r5 * r6)
			r6 = (0.0 - W[16][3])
			r20 = (K[9] * r6)
			r6 = (0.0 - r18)
			r21 = fma(r11, r6, r11)
			r11 = fma(4.2388062808529101, r16, 4.2199997901916504)
			r6 = fma(2.4477617543586674, r16, 2.619999885559082)
			r16 = fma(r3, r17, r9)
			K[11] = (r5 * r8)
			r5 = (0.0 - W[16][1])
			r8 = (K[12] * r5)
			r5 = (0.0 - W[16][2])
			r9 = (0.0 - r20)
			r20 = fma(K[12], r5, r9)
			r5 = fma(r11, r21, r1)
			r1 = fma(r6, r21, r16)
			r21 = (0.0 - W[16][2])
			r6 = (K[11] * r21)
			r21 = (0.0 - W[16][3])
			r16 = (0.0 - r8)
			r8 = fma(K[11], r21, r16)
			r16 = (r20 * r20)
			r21 = fma(r18, 7.059999942779541, r5)
			r5 = fma(r18, 4.2600002288818359, r1)
			r18 = (0.0 - W[16][1])
			r1 = (0.0 - r6)
			r6 = fma(K[9], r18, r1)
			r1 = fma(r8, r8, r16)
			r16 = (r21 * r14)
			r14 = fma(r10, r7, r2)
			r10 = (r4 * r5)
			r4 = fma(r6, r6, r1)
			r1 = fma(r12, r7, r15)
			r12 = rsq(r4)
			K[13] = (r16 * D[3][3])
			r16 = (r14 * D[4][1])
			r4 = (r14 * D[6][1])
			K[15] = (r10 * D[3][2])
			r10 = fma(r13, r7, r19)
			r19 = (r14 * D[5][1])
			r14 = fma(r1, D[4][2], r16)
			r16 = fma(r1, D[6][2], r4)
			r4 = fma(r1, D[5][2], r19)
			K[16] = (r20 * r12)
			r20 = fma(r10, D[4][3], r14)
			K[17] = (r8 * r12)
			r8 = fma(r10, D[5][3], r4)
			K[10] = (r20 + D[4][4])
			K[14] = (r6 * r12)
			r12 = fma(r10, D[6][3], r16)
			K[8] = (r8 + D[5][4])
			K[7] = (r12 + D[6][4])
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
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 1, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[13] * r5)
			r5 = (K[15] * r9)
			r9 = (K[11] * r8)
			r7 = (K[9] * r8)
			r6 = (K[12] * r8)
			r8 = fma(r5, K[16], r9)
			r9 = fma(r5, K[17], r7)
			r7 = (r8 + K[10])
			r8 = fma(r5, K[14], r6)
			r5 = (r9 + K[8])
			r9 = (0.0 + r7)
			r7 = (r8 + K[7])
			r8 = (0.0 + r5)
			r5 = (r9 * W[0][1])
			r6 = (r9 * W[1][1])
			r10 = (0.0 + r7)
			r7 = (r9 * W[2][1])
			r11 = (r9 * W[9][1])
			r12 = (r9 * W[8][1])
			r13 = fma(r8, W[0][2], r5)
			r5 = fma(r8, W[1][2], r6)
			r6 = (r9 * W[3][1])
			r14 = fma(r8, W[2][2], r7)
			r7 = fma(r8, W[8][2], r12)
			r12 = fma(r10, W[0][3], r13)
			r13 = fma(r10, W[1][3], r5)
			r5 = fma(r8, W[3][2], r6)
			r6 = fma(r10, W[2][3], r14)
			r14 = (r12 + W[0][4])
			r12 = (r13 + W[1][4])
			r13 = fma(r10, W[3][3], r5)
			r5 = (r6 + W[2][4])
			r6 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r13 + W[3][4])
			r13 = (r5 + 0)
			r5 = fma(r12, W[7][2], r6)
			r6 = fma(r12, W[6][2], r15)
			r12 = (r9 * W[11][1])
			r9 = fma(r8, W[9][2], r11)
			r11 = fma(r13, W[7][3], r5)
			r5 = fma(r13, W[6][3], r6)
			r6 = fma(r8, W[11][2], r12)
			r8 = fma(r10, W[8][3], r7)
			r7 = fma(r14, W[7][4], r11)
			r11 = fma(r14, W[6][4], r5)
			r5 = (1.0 / r7)
			r7 = fma(r10, W[11][3], r6)
			r6 = fma(r10, W[9][3], r9)
			r10 = (r8 + W[8][4])
			r8 = (r6 + W[9][4])
			r6 = (r11 * r5)
			r11 = (r7 + W[11][4])
			r7 = (r6 * r11)
			r4 = r10
			r2 = r8
			r1 = r7
			r3 = r11
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

