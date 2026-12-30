-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_muzzle__shock_03.lua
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
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[4] = (r1 >= r3)
		K[5] = (not K[4])
		if K[4] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[4] then
			r4 = (r2 * 5.0)
			K[14] = f2i(r4)
		else
			K[14] = 0
		end
		if (not K[5]) then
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
			r1 = fma(r9, r6, r14)
			r14 = fma(r9, r5, r13)
			r13 = fma(r9, r2, r12)
			r9 = r13
			r13 = r14
			r14 = r1
			if r8 then
				r8 = (r2 * r2)
				r1 = fma(r5, r5, r8)
				r8 = fma(r6, r6, r1)
				r1 = rsq(r8)
				r8 = (r1 * r2)
				r2 = (r1 * r5)
				r5 = (r1 * r6)
				r6 = fma(r8, (-0.0010000000474974513), r7)
				r8 = fma(r2, (-0.0010000000474974513), r10)
				r2 = fma(r5, (-0.0010000000474974513), r11)
				r9 = r6
				r13 = r8
				r14 = r2
			end
			r2 = (0.0 - r9)
			r9 = (r7 + r2)
			r2 = (0.0 - r13)
			r13 = (r10 + r2)
			r2 = (0.0 - r14)
			r14 = (r11 + r2)
			r2 = (r9 * D[4][1])
			r8 = (r9 * D[5][1])
			r6 = (r9 * D[6][1])
			r9 = fma(r13, D[4][2], r2)
			r2 = fma(r13, D[5][2], r8)
			r8 = fma(r13, D[6][2], r6)
			r13 = fma(r14, D[4][3], r9)
			r9 = fma(r14, D[5][3], r2)
			r2 = fma(r14, D[6][3], r8)
			r8 = (0.0 + r13)
			r13 = (0.0 + r9)
			r9 = (0.0 + r2)
			r2 = (r8 * r8)
			r14 = fma(r13, r13, r2)
			r2 = fma(r9, r9, r14)
			r14 = sqrt(r2)
			r2 = (r14 < 0.0010000000474974513)
			r14 = (r3 >= 0)
			r6 = (r14 and 1.0 or 0.0)
			r14 = r8
			r8 = r13
			r13 = r9
			if r2 then
				r2 = (r7 * D[6][1])
				r9 = (r7 * D[5][1])
				r5 = (r7 * D[4][1])
				r1 = fma(r10, D[6][2], r2)
				r2 = fma(r10, D[5][2], r9)
				r9 = fma(r10, D[4][2], r5)
				r5 = fma(r11, D[6][3], r1)
				r1 = fma(r11, D[5][3], r2)
				r2 = fma(r11, D[4][3], r9)
				r9 = (0.0 + r5)
				r5 = (0.0 + r1)
				r1 = (0.0 + r2)
				r14 = r1
				r8 = r5
				r13 = r9
			end
			r9 = (r14 * r14)
			r5 = (r3 + 0)
			r1 = (r3 >= 0.18000000715255737)
			r2 = (r1 and 1.0 or 0.0)
			r1 = fma(r8, r8, r9)
			r9 = fma(r13, r13, r1)
			r1 = fma(r6, (-0.46667000651359558), 0.46667000651359558)
			r12 = rsq(r9)
			r9 = (0.0 - r2)
			r15 = fma(r6, r9, r6)
			r9 = fma(r5, 1.5151111013977621, 0.46667000651359558)
			r16 = (r3 + (-0.18000000715255737))
			r17 = (r3 >= 0.43999999761581421)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(r6, (-0.44242000579833984), 0.44242000579833984)
			r6 = A.ScaleAttr[4]
			r19 = fma(r5, 1.4478331891232123, 0.44242000579833984)
			r5 = fma(r9, r15, r1)
			r9 = fma(0.61773064018141821, r16, 0.73939001560211182)
			r1 = (0.0 - r18)
			r20 = fma(r2, r1, r2)
			r1 = A.ScaleAttr[2]
			K[17] = (r12 * r8)
			r8 = fma(0.60607701470584185, r16, 0.70302999019622803)
			r16 = (r3 >= 0.99000000953674316)
			r2 = (r16 and 1.0 or 0.0)
			r16 = (r3 + (-0.43999999761581421))
			r3 = fma(r19, r15, r17)
			r15 = fma(r9, r20, r5)
			r5 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			K[15] = (r12 * r13)
			r13 = (0.0 - W[16][3])
			r19 = (K[17] * r13)
			r13 = (0.0 - r2)
			r21 = fma(r18, r13, r18)
			r13 = fma(0.76363648580125276, r16, 0.89999997615814209)
			r18 = fma((-0.65565454622497243), r16, 0.86061000823974609)
			r16 = fma(r8, r20, r3)
			K[7] = (r12 * r14)
			r12 = (0.0 - W[16][1])
			r14 = (K[15] * r12)
			r12 = (0.0 - W[16][2])
			r20 = (0.0 - r19)
			r19 = fma(K[15], r12, r20)
			r12 = fma(r13, r21, r15)
			r13 = fma(r18, r21, r16)
			r21 = (0.0 - W[16][2])
			r18 = (K[7] * r21)
			r21 = (0.0 - W[16][3])
			r16 = (0.0 - r14)
			r14 = fma(K[7], r21, r16)
			r16 = (r19 * r19)
			r21 = fma(r2, 1.3200000524520874, r12)
			r12 = fma(r2, 0.5, r13)
			r13 = (0.0 - W[16][1])
			r2 = (0.0 - r18)
			r18 = fma(K[17], r13, r2)
			r2 = fma(r14, r14, r16)
			r16 = (r21 * r1)
			r21 = (r4 * r12)
			r4 = fma(r7, r6, r5)
			r7 = fma(r18, r18, r2)
			K[11] = (r16 * D[3][3])
			r16 = rsq(r7)
			K[10] = (r21 * D[3][2])
			r21 = fma(r10, r6, r9)
			r10 = (r4 * D[4][1])
			r9 = fma(r11, r6, r17)
			r6 = (r4 * D[6][1])
			r11 = (r4 * D[5][1])
			r4 = fma(r21, D[4][2], r10)
			K[16] = (r19 * r16)
			K[13] = (r14 * r16)
			r14 = fma(r21, D[5][2], r11)
			r11 = fma(r9, D[4][3], r4)
			r4 = fma(r21, D[6][2], r6)
			r21 = fma(r9, D[5][3], r14)
			K[8] = (r11 + D[4][4])
			K[12] = (r18 * r16)
			r16 = fma(r9, D[6][3], r4)
			K[6] = (r21 + D[5][4])
			K[9] = (r16 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	r1 = i2f(K[3])
	if K[1] then
		r2 = i2f(K[3])
	else
		r2 = 0
	end
	if (not K[2]) then
		r3 = 0
		r4 = 1
		r5 = 0
	else
		if K[4] then
			r2 = i2f(K[14])
		end
		if (not K[5]) then
			r3 = 0
			r4 = 1
			r5 = 0
		else
			r6 = i2f(vid)
			r7 = band(f2i(r6), 1)
			r8 = (r7 ~= 0)
			r7 = band(f2i(r6), 2)
			r6 = (r7 ~= 0)
			if r8 then
				r1 = 0.5
			end
			r7 = r1
			if r6 then
				r1 = 0.5
			else
				r1 = 0
			end
			r9 = r1
			if (not r8) then
				r7 = (-0.5)
			end
			if (not r6) then
				r9 = (-0.5)
			end
			r6 = fma(0.5, 0.89999997615814209, r9)
			r9 = fma(0.5, 0, r7)
			r7 = (K[11] * r6)
			r6 = (K[10] * r9)
			r9 = (K[7] * r7)
			r8 = (K[17] * r7)
			r1 = fma(r6, K[16], r9)
			r9 = (K[15] * r7)
			r7 = fma(r6, K[13], r8)
			r8 = (r1 + K[8])
			r1 = fma(r6, K[12], r9)
			r9 = (r7 + K[6])
			r7 = (0.0 + r8)
			r8 = (r1 + K[9])
			r1 = (0.0 + r9)
			r9 = (r7 * W[0][1])
			r6 = (r7 * W[1][1])
			r10 = (r7 * W[2][1])
			r11 = (0.0 + r8)
			r8 = (r7 * W[9][1])
			r12 = fma(r1, W[0][2], r9)
			r9 = fma(r1, W[1][2], r6)
			r6 = fma(r1, W[2][2], r10)
			r10 = (r7 * W[3][1])
			r13 = fma(r1, W[9][2], r8)
			r8 = fma(r11, W[0][3], r12)
			r12 = fma(r11, W[1][3], r9)
			r9 = fma(r11, W[2][3], r6)
			r6 = fma(r1, W[3][2], r10)
			r10 = fma(r11, W[9][3], r13)
			r13 = (r8 + W[0][4])
			r8 = (r12 + W[1][4])
			r12 = (r9 + W[2][4])
			r9 = fma(r11, W[3][3], r6)
			r6 = (r10 + W[9][4])
			r10 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + 0)
			r12 = (r9 + W[3][4])
			r9 = fma(r8, W[7][2], r10)
			r10 = fma(r8, W[6][2], r14)
			r8 = (r7 * W[11][1])
			r14 = (r7 * W[8][1])
			r7 = fma(r13, W[7][3], r9)
			r9 = fma(r13, W[6][3], r10)
			r13 = fma(r1, W[11][2], r8)
			r8 = fma(r1, W[8][2], r14)
			r14 = fma(r12, W[7][4], r7)
			r7 = fma(r12, W[6][4], r9)
			r12 = (1.0 / r14)
			r14 = fma(r11, W[11][3], r13)
			r13 = fma(r11, W[8][3], r8)
			r11 = (r14 + W[11][4])
			r14 = (r13 + W[8][4])
			r13 = (r7 * r12)
			r7 = (r13 * r11)
			r3 = r14
			r5 = r6
			r2 = r7
			r4 = r11
		end
	end
	return r3, r5, r2, r4
end
return {pre = pre, vert = vert}

