-- oink.industries
-- lua source: lua/zarev/vp/za0473/ew0473_bullet__shock.lua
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
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r8 = (r1 < 0.0010000000474974513)
			r9 = ((-0.074000599547213899) * r7)
			r10 = exp2(r9)
			r9 = fma((-19.495720694526682), r10, 19.495720694526682)
			r10 = (0.0 - r9)
			r9 = (r10 + r7)
			r10 = (r9 * 19.999995231629555)
			r9 = (r10 * 0)
			r10 = (r9 * 0)
			r11 = (r9 * (-1))
			r12 = (r9 * 0)
			r9 = ((-0.074000599547213899) * r7)
			r7 = exp2(r9)
			r9 = fma(r7, (-19.999995231629555), 19.999995231629555)
			r7 = fma(r9, r2, r10)
			r10 = fma(r9, r5, r11)
			r11 = fma(r9, r6, r12)
			r12 = (r1 * (-0.074000599547213899))
			r9 = exp2(r12)
			r12 = fma((-19.495720694526682), r9, 19.495720694526682)
			r9 = (0.0 - r12)
			r12 = (r1 + r9)
			r9 = (r12 * 19.999995231629555)
			r12 = (r9 * 0)
			r9 = (r12 * 0)
			r13 = (r12 * (-1))
			r14 = (r12 * 0)
			r12 = (r1 * (-0.074000599547213899))
			r1 = exp2(r12)
			r12 = fma(r1, (-19.999995231629555), 19.999995231629555)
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
			r14 = (r3 >= 0)
			r6 = (r14 and 1.0 or 0.0)
			r14 = (r3 >= 0.14000000059604645)
			r5 = (r14 and 1.0 or 0.0)
			r14 = fma(r1, D[4][3], r9)
			r9 = fma(r1, D[5][3], r2)
			r2 = fma(r1, D[6][3], r8)
			r1 = (r3 + 0)
			r8 = (0.0 + r14)
			r14 = (0.0 + r9)
			r9 = (0.0 + r2)
			r2 = (r3 >= 0.46000000834465027)
			r13 = (r2 and 1.0 or 0.0)
			r2 = (r8 * r8)
			r12 = fma(r14, r14, r2)
			r2 = fma(r9, r9, r12)
			r12 = sqrt(r2)
			r2 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r17 = fma(r6, (-0.31999999284744263), 0.31999999284744263)
			r18 = fma(r6, (-1.0099999904632568), 1.0099999904632568)
			r19 = (0.0 - r5)
			r20 = fma(r6, r19, r6)
			r19 = fma(r1, 3.6428570592281773, 1.0099999904632568)
			r6 = (r12 < 0.0010000000474974513)
			r12 = A.ScaleAttr[4]
			r21 = fma(r1, 4.1428570060097449, 0.31999999284744263)
			r1 = (0.0 - r13)
			r22 = fma(r5, r1, r5)
			r5 = fma(r19, r20, r18)
			r19 = (r3 + (-0.14000000059604645))
			r18 = r8
			r8 = r14
			r14 = r9
			if r6 then
				r6 = (r7 * D[6][1])
				r9 = (r7 * D[5][1])
				r1 = (r7 * D[4][1])
				r23 = fma(r10, D[6][2], r6)
				r6 = fma(r10, D[5][2], r9)
				r9 = fma(r10, D[4][2], r1)
				r1 = fma(r11, D[6][3], r23)
				r23 = fma(r11, D[5][3], r6)
				r6 = fma(r11, D[4][3], r9)
				r9 = (0.0 + r1)
				r1 = (0.0 + r23)
				r23 = (0.0 + r6)
				r18 = r23
				r8 = r1
				r14 = r9
			end
			r9 = (r18 * r18)
			r1 = fma(0.90624985884642573, r19, 1.5199999809265137)
			r23 = fma(2.0624998457497021, r19, 0.89999997615814209)
			r19 = fma(r7, r12, r2)
			r2 = fma(r21, r20, r17)
			r17 = fma(r8, r8, r9)
			r9 = fma(r10, r12, r15)
			r10 = (r3 + (-0.46000000834465027))
			r15 = (r3 >= 1)
			r3 = (r15 and 1.0 or 0.0)
			r15 = (r19 * D[4][1])
			r20 = fma(r14, r14, r17)
			r17 = fma(r11, r12, r16)
			r12 = rsq(r20)
			r20 = (r19 * D[5][1])
			r11 = (r19 * D[6][1])
			r19 = fma(r1, r22, r5)
			r1 = fma(r9, D[4][2], r15)
			r15 = (0.0 - r3)
			r5 = fma(r13, r15, r13)
			r15 = fma(0.3518519632528529, r10, 1.809999942779541)
			r13 = fma(0.81481493337000865, r10, 1.559999942779541)
			r10 = fma(r23, r22, r2)
			r2 = fma(r9, D[5][2], r20)
			r20 = fma(r9, D[6][2], r11)
			r11 = A.ScaleAttr[2]
			r9 = fma(r17, D[4][3], r1)
			r1 = fma(r15, r5, r19)
			K[14] = (r12 * r8)
			r8 = fma(r13, r5, r10)
			K[13] = (r12 * r14)
			K[11] = (r12 * r18)
			r18 = fma(r17, D[5][3], r2)
			K[9] = (r9 + D[4][4])
			r9 = (0.0 - W[16][3])
			r2 = (K[14] * r9)
			r9 = fma(r3, 2, r8)
			r8 = (0.0 - W[16][1])
			r12 = (K[13] * r8)
			r8 = fma(r17, D[6][3], r20)
			K[17] = (r18 + D[5][4])
			r18 = (0.0 - W[17][1])
			r17 = (K[9] + r18)
			r18 = (0.0 - W[16][2])
			r20 = (0.0 - r2)
			r2 = fma(K[13], r18, r20)
			r20 = (0.0 - W[16][2])
			r18 = (K[11] * r20)
			r20 = (0.0 - W[16][3])
			r14 = (0.0 - r12)
			r12 = fma(K[11], r20, r14)
			r20 = fma(r3, 2, r1)
			r3 = (0.0 - W[17][2])
			r1 = (K[17] + r3)
			r3 = (r17 * r17)
			r17 = (r2 * r2)
			K[16] = (r8 + D[6][4])
			r8 = (0.0 - W[16][1])
			r14 = (0.0 - r18)
			r18 = fma(K[14], r8, r14)
			r14 = (r4 * r9)
			r9 = fma(r1, r1, r3)
			r1 = fma(r12, r12, r17)
			r17 = (r20 * r11)
			r11 = (0.0 - W[17][3])
			r20 = (K[16] + r11)
			K[7] = (r14 * D[3][2])
			r14 = fma(r18, r18, r1)
			K[8] = (r17 * D[3][3])
			r17 = rsq(r14)
			r14 = fma(r20, r20, r9)
			r9 = sqrt(r14)
			K[10] = (r2 * r17)
			K[12] = (r12 * r17)
			r12 = mn(r9, 2)
			K[18] = (r18 * r17)
			K[15] = (r12 * 0.5)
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
			r5 = fma(0.5, 0.60000002384185791, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[8] * r5)
			r5 = (K[7] * r9)
			r9 = (K[11] * r8)
			r7 = (K[14] * r8)
			r6 = (K[13] * r8)
			r8 = fma(r5, K[10], r9)
			r9 = fma(r5, K[12], r7)
			r7 = fma(r5, K[18], r6)
			r5 = (0.0 + r8)
			r8 = (0.0 + r9)
			r9 = (0.0 + r7)
			r7 = fma(K[15], r5, K[9])
			r5 = fma(K[15], r8, K[17])
			r8 = fma(K[15], r9, K[16])
			r9 = (r7 * W[11][1])
			r6 = (r7 * W[10][1])
			r10 = (r7 * W[9][1])
			r11 = (r7 * W[8][1])
			r7 = fma(r5, W[11][2], r9)
			r9 = fma(r5, W[10][2], r6)
			r6 = fma(r5, W[9][2], r10)
			r10 = fma(r5, W[8][2], r11)
			r5 = fma(r8, W[11][3], r7)
			r7 = fma(r8, W[10][3], r9)
			r9 = fma(r8, W[9][3], r6)
			r6 = fma(r8, W[8][3], r10)
			r8 = (r5 + W[11][4])
			r5 = (r7 + W[10][4])
			r7 = (r9 + W[9][4])
			r9 = (r6 + W[8][4])
			r3 = r9
			r4 = r7
			r1 = r5
			r2 = r8
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

