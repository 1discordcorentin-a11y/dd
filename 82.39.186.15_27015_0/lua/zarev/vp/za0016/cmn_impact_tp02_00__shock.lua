-- oink.industries
-- lua source: lua/zarev/vp/za0016/cmn_impact_tp02_00__shock.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			r9 = (r1 * (-0.11247471066569367))
			r12 = exp2(r9)
			r9 = fma((-12.826839130869992), r12, 12.826839130869992)
			r12 = (0.0 - r9)
			r9 = (r1 + r12)
			r12 = (r9 * 13.333335452609928)
			r9 = (r12 * 0)
			r12 = (r9 * 0)
			r13 = (r9 * (-1))
			r14 = (r9 * 0)
			r9 = (r1 * (-0.11247471066569367))
			r1 = exp2(r9)
			r9 = fma(r1, (-13.333335452609928), 13.333335452609928)
			r1 = fma(r9, r5, r13)
			r13 = fma(r9, r6, r14)
			r14 = fma(r9, r2, r12)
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
			r2 = (r9 * D[4][1])
			r8 = (r9 * D[6][1])
			r6 = (r9 * D[5][1])
			r9 = (0.0 - r1)
			r1 = (r11 + r9)
			r9 = fma(r14, D[4][2], r2)
			r2 = fma(r14, D[6][2], r8)
			r8 = fma(r14, D[5][2], r6)
			r6 = (r3 + 0)
			r14 = fma(r1, D[4][3], r9)
			r9 = fma(r1, D[6][3], r2)
			r2 = fma(r1, D[5][3], r8)
			r1 = (0.0 + r14)
			r14 = fma(r6, 8.8750006752088826, 1)
			r8 = (0.0 + r2)
			r2 = (0.0 + r9)
			r9 = (r1 * r1)
			r5 = (r3 >= 0)
			r13 = (r5 and 1.0 or 0.0)
			r5 = (r3 >= 0.079999998211860657)
			r12 = (r5 and 1.0 or 0.0)
			r5 = fma(r8, r8, r9)
			r9 = fma(r6, 8.8750006752088826, 1)
			r6 = (r3 + (-0.079999998211860657))
			r15 = fma(r13, (-1), 1)
			r16 = (0.0 - r12)
			r17 = fma(r13, r16, r13)
			r16 = fma(r13, (-1), 1)
			r13 = fma(r2, r2, r5)
			r5 = (r3 + (-0.15999999642372131))
			r18 = sqrt(r13)
			r13 = (r3 >= 0.15999999642372131)
			r19 = (r13 and 1.0 or 0.0)
			r13 = fma(5.7500006053596877, r6, 1.7100000381469727)
			r20 = A.ScaleAttr[4]
			r21 = fma(r9, r17, r15)
			r9 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r23 = fma(5.7500006053596877, r6, 1.7100000381469727)
			r6 = (0.0 - r19)
			r24 = fma(r12, r6, r12)
			r6 = (r3 >= 0.27000001072883606)
			r12 = (r6 and 1.0 or 0.0)
			r6 = fma(r14, r17, r16)
			r14 = (r18 < 0.0010000000474974513)
			r18 = fma(2.909089923890297, r5, 2.1700000762939453)
			r16 = (r3 >= 0.54000002145767212)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma(r23, r24, r21)
			r21 = (0.0 - r12)
			r23 = fma(r19, r21, r19)
			r19 = fma(r13, r24, r6)
			r13 = fma(2.909089923890297, r5, 2.1700000762939453)
			r5 = (r3 + (-0.27000001072883606))
			r24 = fma(r18, r23, r16)
			r18 = (0.0 - r17)
			r16 = fma(r12, r18, r12)
			r18 = r1
			r1 = r8
			r8 = r2
			if r14 then
				r14 = (r7 * D[6][1])
				r2 = (r7 * D[5][1])
				r12 = (r7 * D[4][1])
				r6 = fma(r10, D[6][2], r14)
				r14 = fma(r10, D[5][2], r2)
				r2 = fma(r10, D[4][2], r12)
				r12 = fma(r11, D[6][3], r6)
				r6 = fma(r11, D[5][3], r14)
				r14 = fma(r11, D[4][3], r2)
				r2 = (0.0 + r12)
				r12 = (0.0 + r6)
				r6 = (0.0 + r14)
				r18 = r6
				r1 = r12
				r8 = r2
			end
			r2 = (r18 * r18)
			r12 = fma(r7, r20, r9)
			r7 = fma(r13, r23, r19)
			r23 = fma(r10, r20, r15)
			r10 = fma(1.0370368898650806, r5, 2.4900000095367432)
			r15 = fma(1.0370368898650806, r5, 2.4900000095367432)
			r5 = fma(r1, r1, r2)
			r2 = (r12 * D[4][1])
			r19 = (r3 >= 1)
			r13 = (r19 and 1.0 or 0.0)
			r19 = (r3 + (-0.54000002145767212))
			r3 = (r12 * D[5][1])
			r9 = fma(r8, r8, r5)
			r5 = fma(r11, r20, r22)
			r11 = A.ScaleAttr[2]
			r22 = fma(r23, D[4][2], r2)
			r2 = rsq(r9)
			r9 = (r12 * D[6][1])
			r12 = fma(0.50000006478766035, r19, 2.7699999809265137)
			r20 = fma(r23, D[5][2], r3)
			r3 = fma(0.50000006478766035, r19, 2.7699999809265137)
			r19 = fma(r10, r16, r24)
			r24 = fma(r5, D[4][3], r22)
			r22 = fma(r23, D[6][2], r9)
			r9 = (0.0 - r13)
			r23 = fma(r17, r9, r17)
			r9 = fma(r5, D[5][3], r20)
			r20 = fma(r15, r16, r7)
			K[11] = (r24 + D[4][4])
			K[10] = (r2 * r1)
			K[7] = (r2 * r8)
			r8 = fma(r12, r23, r19)
			r19 = fma(r3, r23, r20)
			K[18] = (r9 + D[5][4])
			r9 = (0.0 - W[17][1])
			r3 = (K[11] + r9)
			r9 = (0.0 - W[16][3])
			r23 = (K[10] * r9)
			K[12] = (r2 * r18)
			r18 = (0.0 - W[16][1])
			r2 = (K[7] * r18)
			r18 = fma(r13, 3, r19)
			r19 = (0.0 - W[17][2])
			r9 = (K[18] + r19)
			r19 = (r3 * r3)
			r3 = (0.0 - W[16][2])
			r20 = (0.0 - r23)
			r23 = fma(K[7], r3, r20)
			r3 = fma(r13, 3, r8)
			r8 = (0.0 - W[16][2])
			r13 = (K[12] * r8)
			r8 = (0.0 - W[16][3])
			r20 = (0.0 - r2)
			r2 = fma(K[12], r8, r20)
			r20 = fma(r5, D[6][3], r22)
			r22 = fma(r9, r9, r19)
			r19 = (r23 * r23)
			r9 = (0.0 - W[16][1])
			r5 = (0.0 - r13)
			r13 = fma(K[10], r9, r5)
			r9 = (r3 * r11)
			K[17] = (r20 + D[6][4])
			r20 = (r4 * r18)
			r18 = fma(r2, r2, r19)
			K[14] = (r9 * D[3][3])
			r9 = (0.0 - W[17][3])
			r19 = (K[17] + r9)
			r9 = fma(r13, r13, r18)
			K[13] = (r20 * D[3][2])
			r20 = rsq(r9)
			r9 = fma(r19, r19, r22)
			r19 = sqrt(r9)
			K[15] = (r23 * r20)
			K[16] = (r13 * r20)
			r13 = mn(r19, 4)
			K[8] = (r2 * r20)
			K[9] = (r13 * 0.25)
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
		r5 = i2f(K[4])
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r6 = i2f(vid)
			r7 = band(f2i(r6), 1)
			r8 = (r7 ~= 0)
			r7 = band(f2i(r6), 2)
			r6 = (r7 ~= 0)
			if r8 then
				r7 = 0.5
			else
				r7 = 0
			end
			r9 = r7
			if r6 then
				r5 = 0.5
			end
			r7 = r5
			if (not r8) then
				r9 = (-0.5)
			end
			if (not r6) then
				r7 = (-0.5)
			end
			r6 = fma(0.5, 0.89999997615814209, r7)
			r7 = (K[14] * r6)
			r6 = fma(0.5, 0, r9)
			r9 = (K[12] * r7)
			r8 = (K[10] * r7)
			r5 = (K[7] * r7)
			r7 = (K[13] * r6)
			r6 = fma(r7, K[15], r9)
			r9 = fma(r7, K[16], r5)
			r5 = (0.0 + r6)
			r6 = fma(r7, K[8], r8)
			r7 = fma(K[9], r5, K[11])
			r5 = (0.0 + r6)
			r6 = (0.0 + r9)
			r9 = (r7 * W[11][1])
			r8 = fma(K[9], r5, K[18])
			r5 = (r7 * W[10][1])
			r10 = (r7 * W[9][1])
			r11 = (r7 * W[8][1])
			r7 = fma(K[9], r6, K[17])
			r6 = fma(r8, W[11][2], r9)
			r9 = fma(r8, W[10][2], r5)
			r5 = fma(r8, W[9][2], r10)
			r10 = fma(r8, W[8][2], r11)
			r8 = fma(r7, W[11][3], r6)
			r6 = fma(r7, W[10][3], r9)
			r9 = fma(r7, W[9][3], r5)
			r5 = fma(r7, W[8][3], r10)
			r7 = (r8 + W[11][4])
			r8 = (r6 + W[10][4])
			r6 = (r9 + W[9][4])
			r9 = (r5 + W[8][4])
			r2 = r9
			r3 = r6
			r1 = r8
			r4 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

