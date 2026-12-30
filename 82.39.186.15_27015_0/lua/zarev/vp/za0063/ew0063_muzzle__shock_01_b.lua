-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_muzzle__shock_01_b.lua
local H = ...
local band = H.band
local clamp = H.clamp
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22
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
			r9 = ((-0.11247471066569367) * r7)
			r10 = exp2(r9)
			r9 = fma((-12.826839130869992), r10, 12.826839130869992)
			r10 = (0.0 - r9)
			r9 = (r10 + r7)
			r10 = (r9 * 13.333335452609928)
			r9 = (r10 * 0)
			r10 = (r9 * 0)
			r11 = (r9 * (-1))
			r12 = (r9 * 0)
			r9 = ((-0.11247471066569367) * r7)
			r7 = exp2(r9)
			r9 = fma(r7, (-13.333335452609928), 13.333335452609928)
			r7 = fma(r9, r2, r10)
			r10 = fma(r9, r5, r11)
			r11 = fma(r9, r6, r12)
			r12 = (r1 * (-0.11247471066569367))
			r9 = exp2(r12)
			r12 = fma((-12.826839130869992), r9, 12.826839130869992)
			r9 = (0.0 - r12)
			r12 = (r1 + r9)
			r9 = (r12 * 13.333335452609928)
			r12 = (r9 * 0)
			r9 = (r12 * 0)
			r13 = (r12 * (-1))
			r14 = (r12 * 0)
			r12 = (r1 * (-0.11247471066569367))
			r1 = exp2(r12)
			r12 = fma(r1, (-13.333335452609928), 13.333335452609928)
			r1 = fma(r12, r5, r13)
			r13 = fma(r12, r6, r14)
			r14 = fma(r12, r2, r9)
			r9 = r14
			r14 = r1
			r1 = r13
			if r8 then
				r8 = (r2 * r2)
				r13 = fma(r5, r5, r8)
				r8 = fma(r6, r6, r13)
				r13 = rsq(r8)
				r8 = (r13 * r2)
				r2 = (r13 * r5)
				r5 = (r13 * r6)
				r6 = fma(r8, (-0.0010000000474974513), r7)
				r8 = fma(r2, (-0.0010000000474974513), r10)
				r2 = fma(r5, (-0.0010000000474974513), r11)
				r9 = r6
				r14 = r8
				r1 = r2
			end
			r2 = (0.0 - r9)
			r9 = (r7 + r2)
			r2 = (0.0 - r14)
			r14 = (r10 + r2)
			r2 = (0.0 - r1)
			r1 = (r11 + r2)
			r2 = (r9 * D[4][1])
			r8 = (r9 * D[5][1])
			r6 = (r9 * D[6][1])
			r9 = fma(r14, D[4][2], r2)
			r2 = fma(r14, D[5][2], r8)
			r8 = fma(r14, D[6][2], r6)
			r6 = fma(r1, D[4][3], r9)
			r9 = fma(r1, D[5][3], r2)
			r2 = fma(r1, D[6][3], r8)
			r1 = (r3 >= 0)
			r8 = (r1 and 1.0 or 0.0)
			r1 = (0.0 + r6)
			r6 = (0.0 + r9)
			r9 = (0.0 + r2)
			r2 = fma(r8, (-1), 1)
			r14 = (r1 * r1)
			r5 = fma(r8, (-1), 1)
			r13 = fma(r6, r6, r14)
			r14 = fma(r9, r9, r13)
			r13 = sqrt(r14)
			r14 = (r13 < 0.0010000000474974513)
			r13 = (r3 + 0)
			r12 = fma(r13, 8.8750006752088826, 1)
			r15 = fma(r13, 8.8750006752088826, 1)
			r13 = (r3 >= 0.27000001072883606)
			r16 = (r13 and 1.0 or 0.0)
			r13 = (r3 >= 0.079999998211860657)
			r17 = (r13 and 1.0 or 0.0)
			r13 = (r3 + (-0.079999998211860657))
			r18 = (r3 >= 0.15999999642372131)
			r19 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r17)
			r20 = fma(r8, r18, r8)
			r18 = r1
			r1 = r6
			r6 = r9
			if r14 then
				r14 = (r7 * D[6][1])
				r9 = (r7 * D[5][1])
				r8 = (r7 * D[4][1])
				r21 = fma(r10, D[6][2], r14)
				r14 = fma(r10, D[5][2], r9)
				r9 = fma(r10, D[4][2], r8)
				r8 = fma(r11, D[6][3], r21)
				r21 = fma(r11, D[5][3], r14)
				r14 = fma(r11, D[4][3], r9)
				r9 = (0.0 + r8)
				r8 = (0.0 + r21)
				r21 = (0.0 + r14)
				r18 = r21
				r1 = r8
				r6 = r9
			end
			r9 = (r18 * r18)
			r8 = fma(r15, r20, r5)
			r15 = (0.0 - r19)
			r5 = fma(r17, r15, r17)
			r17 = fma(5.7500006053596877, r13, 1.7100000381469727)
			r15 = (r3 + (-0.15999999642372131))
			r21 = fma(r1, r1, r9)
			r9 = fma(5.7500006053596877, r13, 1.7100000381469727)
			r13 = fma(r12, r20, r2)
			r20 = (0.0 - r16)
			r2 = fma(r19, r20, r19)
			r20 = fma(r17, r5, r8)
			r17 = A.ScaleAttr[2]
			r8 = fma(2.909089923890297, r15, 2.1700000762939453)
			r19 = fma(r6, r6, r21)
			r21 = (r3 + (-0.27000001072883606))
			r12 = rsq(r19)
			r19 = (r3 >= 0.54000002145767212)
			r14 = (r19 and 1.0 or 0.0)
			r19 = fma(2.909089923890297, r15, 2.1700000762939453)
			r15 = fma(r9, r5, r13)
			r5 = fma(r8, r2, r20)
			r8 = (r3 >= 1)
			r20 = (r8 and 1.0 or 0.0)
			r8 = fma(1.0370368898650806, r21, 2.4900000095367432)
			r9 = fma(1.0370368898650806, r21, 2.4900000095367432)
			r21 = A.ScaleAttr[4]
			r13 = (0.0 - r14)
			r22 = fma(r16, r13, r16)
			r13 = (r3 + (-0.54000002145767212))
			r3 = fma(r19, r2, r15)
			r19 = (0.0 - r20)
			r15 = fma(r14, r19, r14)
			K[12] = (r12 * r1)
			r1 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r2 = fma(r9, r22, r5)
			K[8] = (r12 * r6)
			r6 = fma(0.50000006478766035, r13, 2.7699999809265137)
			r9 = fma(0.50000006478766035, r13, 2.7699999809265137)
			r13 = fma(r8, r22, r3)
			r8 = (0.0 - W[16][3])
			r22 = (K[12] * r8)
			K[14] = (r12 * r18)
			r18 = (0.0 - W[16][1])
			r12 = (K[8] * r18)
			r18 = fma(r6, r15, r2)
			r2 = fma(r9, r15, r13)
			r9 = (0.0 - W[16][2])
			r13 = (0.0 - r22)
			r22 = fma(K[8], r9, r13)
			r9 = (0.0 - W[16][2])
			r13 = (K[14] * r9)
			r9 = (0.0 - W[16][3])
			r15 = (0.0 - r12)
			r12 = fma(K[14], r9, r15)
			r15 = fma(r20, 3, r18)
			r18 = fma(r20, 3, r2)
			r2 = (r22 * r22)
			r20 = (0.0 - W[16][1])
			r9 = (0.0 - r13)
			r13 = fma(K[12], r20, r9)
			r9 = (r15 * r17)
			r15 = (r4 * r18)
			r4 = fma(r12, r12, r2)
			r2 = fma(r7, r21, r1)
			K[10] = (r9 * D[3][3])
			r9 = fma(r10, r21, r19)
			r10 = fma(r13, r13, r4)
			r4 = (r2 * D[4][1])
			r19 = rsq(r10)
			K[16] = (r15 * D[3][2])
			r15 = fma(r11, r21, r14)
			r11 = (r2 * D[5][1])
			r14 = (r2 * D[6][1])
			r2 = fma(r9, D[4][2], r4)
			r4 = fma(r9, D[5][2], r11)
			r11 = fma(r9, D[6][2], r14)
			r14 = fma(r15, D[4][3], r2)
			K[7] = (r22 * r19)
			K[17] = (r12 * r19)
			r12 = fma(r15, D[5][3], r4)
			K[15] = (r13 * r19)
			r19 = fma(r15, D[6][3], r11)
			K[11] = (r14 + D[4][4])
			K[13] = (r12 + D[5][4])
			K[9] = (r19 + D[6][4])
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
		r2 = 0
		r3 = 1
		r4 = 0
	else
		r5 = i2f(K[4])
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r6 = i2f(vid)
			r7 = band(f2i(r6), 1)
			r8 = (r7 ~= 0)
			r7 = band(f2i(r6), 2)
			r6 = (r7 ~= 0)
			if r8 then
				r5 = 0.5
			end
			r7 = r5
			if r6 then
				r5 = 0.5
			else
				r5 = 0
			end
			r9 = r5
			if (not r8) then
				r7 = (-0.5)
			end
			if (not r6) then
				r9 = (-0.5)
			end
			r6 = fma(0.5, 1, r9)
			r9 = fma(0.5, 0, r7)
			r7 = (K[10] * r6)
			r6 = (K[16] * r9)
			r9 = (K[14] * r7)
			r8 = (K[12] * r7)
			r5 = (K[8] * r7)
			r7 = fma(r6, K[7], r9)
			r9 = fma(r6, K[17], r8)
			r8 = fma(r6, K[15], r5)
			r6 = (r7 + K[11])
			r7 = (r9 + K[13])
			r9 = (r8 + K[9])
			r8 = (0.0 + r6)
			r6 = (0.0 + r7)
			r7 = (0.0 + r9)
			r9 = (r8 * W[0][1])
			r5 = (r8 * W[1][1])
			r10 = (r8 * W[2][1])
			r11 = (r8 * W[9][1])
			r12 = fma(r6, W[0][2], r9)
			r9 = fma(r6, W[1][2], r5)
			r5 = fma(r6, W[2][2], r10)
			r10 = (r8 * W[3][1])
			r13 = fma(r6, W[9][2], r11)
			r11 = fma(r7, W[0][3], r12)
			r12 = fma(r7, W[1][3], r9)
			r9 = fma(r7, W[2][3], r5)
			r5 = fma(r7, W[9][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = fma(r6, W[3][2], r10)
			r10 = (r9 + W[2][4])
			r9 = (r5 + W[9][4])
			r5 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = fma(r7, W[3][3], r12)
			r12 = (r10 + 0)
			r10 = fma(r11, W[7][2], r5)
			r5 = fma(r11, W[6][2], r14)
			r14 = (r13 + W[3][4])
			r13 = (r8 * W[11][1])
			r11 = (r8 * W[8][1])
			r8 = fma(r12, W[7][3], r10)
			r10 = fma(r12, W[6][3], r5)
			r5 = fma(r6, W[11][2], r13)
			r13 = fma(r6, W[8][2], r11)
			r11 = fma(r14, W[7][4], r8)
			r8 = fma(r14, W[6][4], r10)
			r10 = (1.0 / r11)
			r11 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[8][3], r13)
			r13 = (r11 + W[11][4])
			r11 = (r8 * r10)
			r10 = (r5 + W[8][4])
			r5 = (r11 * r13)
			r2 = r10
			r4 = r9
			r1 = r5
			r3 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

