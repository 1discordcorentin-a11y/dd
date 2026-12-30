-- oink.industries
-- lua source: lua/zarev/vp/za0053/ew0053_bullet__fire_sprite_tate.lua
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
			K[13] = f2i(r4)
		else
			K[13] = 0
		end
		r4 = i2f(K[13])
		if (not K[5]) then
		else
			r2 = A.RandomAttr[1]
			r5 = (D[8][1] * D[8][1])
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[10][2], D[10][2], r5)
			r5 = A.ScaleAttr[1]
			r9 = fma(D[8][3], D[8][3], r7)
			r7 = fma(D[9][3], D[9][3], r8)
			r8 = sqrt(r9)
			r10 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r7)
			r11 = (r8 > 0.0)
			K[18] = sqrt(r10)
			r8 = mn(0.0, r2)
			r2 = (r6 > 0.0)
			r6 = r7
			r12 = r5
			r13 = r10
			if r11 then
				r14 = rsq(r9)
				r4 = r14
			end
			r14 = (r8 + (-0.0))
			r8 = clamp(r14, 0.0, 1.0)
			r14 = r4
			if (not r11) then
				r14 = 0
			end
			r4 = r14
			r9 = (r8 + r5)
			if r2 then
				r8 = rsq(r7)
				r6 = r8
			end
			if r11 then
				r8 = (r14 * D[8][1])
				r7 = r8
			else
				r7 = 0
			end
			r8 = (K[18] > 0.0)
			if r11 then
				r5 = (r14 * D[9][1])
				r12 = r5
			end
			r5 = r12
			if r11 then
				r12 = (r14 * D[10][1])
				r4 = r12
			end
			if (not r11) then
				r5 = 0
			end
			if r8 then
				r11 = rsq(r10)
				r13 = r11
			end
			if r2 then
				r11 = (r6 * D[8][2])
				r10 = r11
			else
				r10 = 0
			end
			r11 = r10
			if r2 then
				r10 = (r6 * D[9][2])
				r12 = r10
			else
				r12 = 0
			end
			r10 = r12
			if r2 then
				r12 = (r6 * D[10][2])
				r6 = r12
			else
				r6 = 0
			end
			if (not r2) then
				r10 = 0
			end
			if (not r2) then
				r11 = 0
			end
			if r8 then
				r2 = (r13 * D[8][3])
				r12 = r2
			else
				r12 = 0
			end
			if r8 then
				r2 = (r13 * D[9][3])
				r14 = r2
			else
				r14 = 0
			end
			if r8 then
				r8 = (r13 * D[10][3])
				r13 = r8
			else
				r13 = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r16 = (r1 + D[2][4])
			r17 = (r16 * (-1/0))
			r18 = exp2(r17)
			r17 = fma((-0), r18, 0)
			r18 = (0.0 - r17)
			r17 = (r16 + r18)
			r18 = (r17 * 1)
			r17 = (r18 * 4.0000002627493814e-05)
			r18 = (r17 * 0)
			r19 = (r17 * 1)
			r20 = (r17 * 0)
			r17 = (r19 * r10)
			r21 = (r19 * r14)
			r22 = (r19 * r5)
			r19 = fma(r18, r11, r17)
			r17 = fma(r18, r12, r21)
			r21 = fma(r18, r7, r22)
			r22 = (r16 * (-1/0))
			r16 = exp2(r22)
			r22 = fma(r16, (-1), 1)
			r16 = fma(r20, r4, r21)
			r21 = fma(r20, r13, r17)
			r17 = fma(r20, r6, r19)
			r19 = (r1 * (-1/0))
			r20 = exp2(r19)
			r19 = fma((-0), r20, 0)
			r20 = (0.0 - r19)
			r19 = (r1 + r20)
			r20 = (r19 * 1)
			r19 = (r20 * 4.0000002627493814e-05)
			r20 = (r19 * 0)
			r18 = (r19 * 1)
			r23 = (r19 * 0)
			r19 = (r18 * r10)
			r10 = (r18 * r14)
			r14 = (r18 * r5)
			r5 = fma(r22, r8, r16)
			r16 = fma(r22, r2, r17)
			r17 = fma(r22, r15, r21)
			r22 = fma(r20, r11, r19)
			r11 = fma(r20, r12, r10)
			r10 = fma(r20, r7, r14)
			r14 = (r1 * (-1/0))
			r7 = exp2(r14)
			r14 = fma(r7, (-1), 1)
			r7 = fma(r23, r6, r22)
			r22 = (r1 < 0.0010000000474974513)
			r1 = fma(r23, r4, r10)
			r4 = fma(r23, r13, r11)
			r23 = fma(r14, r2, r7)
			r7 = fma(r14, r15, r4)
			r4 = fma(r14, r8, r1)
			r14 = r4
			r4 = r23
			r23 = r7
			if r22 then
				r22 = (r8 * r8)
				r7 = fma(r2, r2, r22)
				r22 = fma(r15, r15, r7)
				r7 = rsq(r22)
				r22 = (r7 * r8)
				r8 = (r7 * r2)
				r2 = (r7 * r15)
				r7 = fma(r22, (-0.0010000000474974513), r5)
				r22 = fma(r8, (-0.0010000000474974513), r16)
				r8 = fma(r2, (-0.0010000000474974513), r17)
				r14 = r7
				r4 = r22
				r23 = r8
			end
			r8 = (0.0 - r14)
			r14 = (r5 + r8)
			r8 = (0.0 - r4)
			r4 = (r16 + r8)
			r8 = (0.0 - r23)
			r23 = (r17 + r8)
			r8 = (r14 * D[4][1])
			r22 = (r14 * D[5][1])
			r7 = (r14 * D[6][1])
			r14 = fma(r4, D[4][2], r8)
			r8 = fma(r4, D[5][2], r22)
			r22 = fma(r23, D[4][3], r14)
			r14 = fma(r4, D[6][2], r7)
			r7 = fma(r23, D[5][3], r8)
			r8 = (0.0 + r22)
			r22 = fma(r23, D[6][3], r14)
			r14 = (0.0 + r7)
			r7 = (r8 * r8)
			r23 = (0.0 + r22)
			r22 = (r3 >= 0)
			r4 = (r22 and 1.0 or 0.0)
			r22 = fma(r14, r14, r7)
			r7 = (r3 >= 0.079999998211860657)
			r2 = (r7 and 1.0 or 0.0)
			r7 = (r3 + 0)
			r15 = (r3 + (-0.079999998211860657))
			r1 = fma(r4, 0, 0)
			r13 = fma(r23, r23, r22)
			r22 = fma(r4, (-1), 1)
			r11 = sqrt(r13)
			r13 = (0.0 - r2)
			r10 = fma(r4, r13, r4)
			r13 = fma(9.3750002095475846, r7, 0)
			r4 = fma(8.8750006752088826, r7, 1)
			r7 = A.ScaleAttr[4]
			r6 = fma(5.6666663355297642, r15, 0.75)
			r20 = fma(5.1111113318690462, r15, 1.7100000381469727)
			r15 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r19 = A.LocalPosAttr[3]
			r21 = (r3 >= 0.17000000178813934)
			r18 = (r21 and 1.0 or 0.0)
			r21 = fma(r13, r10, r1)
			r13 = fma(r4, r10, r22)
			r22 = (r3 + (-0.17000000178813934))
			r10 = (r11 < 0.0010000000474974513)
			r11 = (0.0 - r18)
			r4 = fma(r2, r11, r2)
			r2 = (r3 >= 0.28999999165534973)
			r11 = (r2 and 1.0 or 0.0)
			r2 = fma(4.5000000620881764, r22, 1.2599999904632568)
			r1 = fma(2.6666663355297233, r22, 2.1700000762939453)
			r22 = fma(r6, r4, r21)
			r21 = fma(r20, r4, r13)
			r20 = (r3 + (-0.28999999165534973))
			r4 = (r3 >= 0.56999999284744263)
			r13 = (r4 and 1.0 or 0.0)
			r4 = (0.0 - r11)
			r6 = fma(r18, r4, r18)
			r18 = r8
			r8 = r14
			r14 = r23
			if r10 then
				r10 = (r5 * D[6][1])
				r23 = (r5 * D[5][1])
				r4 = (r5 * D[4][1])
				r24 = fma(r16, D[6][2], r10)
				r10 = fma(r16, D[5][2], r23)
				r23 = fma(r16, D[4][2], r4)
				r4 = fma(r17, D[6][3], r24)
				r24 = fma(r17, D[5][3], r10)
				r10 = fma(r17, D[4][3], r23)
				r23 = (0.0 + r4)
				r4 = (0.0 + r24)
				r24 = (0.0 + r10)
				r18 = r24
				r8 = r4
				r14 = r23
			end
			r23 = (r18 * r18)
			r4 = fma(r2, r6, r22)
			r22 = (0.0 - r13)
			r2 = fma(r11, r22, r11)
			r11 = fma(1.8214285296140886, r20, 1.7999999523162842)
			r22 = fma(0.99999989356313479, r20, 2.4900000095367432)
			r20 = fma(r16, r7, r12)
			r16 = fma(r8, r8, r23)
			r23 = fma(r1, r6, r21)
			r21 = fma(r17, r7, r19)
			r17 = fma(r11, r2, r4)
			r11 = fma(r5, r7, r15)
			r5 = (r3 >= 1)
			r15 = (r5 and 1.0 or 0.0)
			r5 = fma(r14, r14, r16)
			r16 = (r3 + (-0.56999999284744263))
			r3 = rsq(r5)
			r5 = fma(r22, r2, r23)
			r23 = A.ScaleAttr[2]
			r22 = (r11 * D[4][1])
			r2 = (r11 * D[5][1])
			r7 = (0.0 - r15)
			r4 = fma(r13, r7, r13)
			r7 = fma(1.604651269169997, r16, 2.309999942779541)
			r13 = fma(0.53488375638999897, r16, 2.7699999809265137)
			r16 = fma(r20, D[4][2], r22)
			r22 = fma(r20, D[5][2], r2)
			r2 = fma(r7, r4, r17)
			K[11] = (r3 * r8)
			r8 = fma(r21, D[4][3], r16)
			r16 = (r11 * D[6][1])
			K[16] = (r3 * r14)
			r14 = fma(r21, D[5][3], r22)
			K[14] = (r3 * r18)
			r18 = (0.0 - W[16][3])
			r3 = (K[11] * r18)
			K[19] = (r8 + D[4][4])
			r8 = fma(r20, D[6][2], r16)
			r16 = (0.0 - W[16][1])
			r20 = (K[16] * r16)
			r16 = fma(r13, r4, r5)
			K[10] = (r14 + D[5][4])
			r14 = (0.0 - W[16][2])
			r4 = (0.0 - r3)
			r3 = fma(K[16], r14, r4)
			r4 = (0.0 - W[17][1])
			r14 = (K[19] + r4)
			r4 = fma(r21, D[6][3], r8)
			r8 = (0.0 - W[16][3])
			r21 = (0.0 - r20)
			r20 = fma(K[14], r8, r21)
			r21 = (0.0 - W[16][2])
			r8 = (K[14] * r21)
			r21 = fma(r15, 3, r16)
			r16 = (r3 * r3)
			r13 = (0.0 - W[17][2])
			r5 = (K[10] + r13)
			r13 = (r14 * r14)
			K[9] = (r4 + D[6][4])
			r4 = (0.0 - W[16][1])
			r14 = (0.0 - r8)
			r8 = fma(K[11], r4, r14)
			r14 = fma(r15, 3, r2)
			r15 = fma(r20, r20, r16)
			r16 = (r21 * r23)
			r21 = fma(r5, r5, r13)
			r13 = (0.0 - W[17][3])
			r5 = (K[9] + r13)
			r13 = (r9 * r14)
			r14 = fma(r8, r8, r15)
			r15 = rsq(r14)
			K[8] = (r16 * D[3][3])
			r16 = fma(r5, r5, r21)
			r21 = sqrt(r16)
			K[12] = (r13 * D[3][2])
			K[15] = (r3 * r15)
			K[17] = (r20 * r15)
			r20 = mn(r21, 5)
			K[6] = (r8 * r15)
			K[7] = (r20 * 0.20000000000000001)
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
		if K[4] then
			r1 = i2f(K[13])
		end
		if (not K[5]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = r5
			r7 = K[18]
			r8 = band(f2i(r5), 1)
			r9 = (r8 ~= 0)
			r8 = band(f2i(r5), 2)
			r5 = (r8 ~= 0)
			if r9 then
				r6 = 0.5
			end
			r8 = r6
			if r5 then
				r7 = 0.5
			end
			r6 = r7
			if (not r9) then
				r8 = (-0.5)
			end
			if (not r5) then
				r6 = (-0.5)
			end
			r5 = fma(0.5, 1, r6)
			r6 = fma(0.5, 0, r8)
			r8 = (K[8] * r5)
			r5 = (K[12] * r6)
			r6 = (K[14] * r8)
			r9 = (K[11] * r8)
			r7 = (K[16] * r8)
			r8 = fma(r5, K[15], r6)
			r6 = fma(r5, K[17], r9)
			r9 = fma(r5, K[6], r7)
			r5 = (0.0 + r8)
			r8 = (0.0 + r6)
			r6 = (0.0 + r9)
			r9 = fma(K[7], r5, K[19])
			r5 = fma(K[7], r8, K[10])
			r8 = fma(K[7], r6, K[9])
			r6 = (r9 * W[0][1])
			r7 = (r9 * W[1][1])
			r10 = (r9 * W[2][1])
			r11 = fma(r5, W[0][2], r6)
			r6 = fma(r5, W[1][2], r7)
			r7 = fma(r5, W[2][2], r10)
			r10 = (r9 * W[3][1])
			r12 = fma(r8, W[0][3], r11)
			r11 = fma(r8, W[1][3], r6)
			r6 = fma(r8, W[2][3], r7)
			r7 = fma(r5, W[3][2], r10)
			r10 = (r12 + W[0][4])
			r12 = (r11 + W[1][4])
			r11 = (r6 + W[2][4])
			r6 = fma(r8, W[3][3], r7)
			r7 = (r10 * W[7][1])
			r13 = (r10 * W[6][1])
			r10 = (r11 + 0.10000000149011612)
			r11 = (r6 + W[3][4])
			r6 = fma(r12, W[7][2], r7)
			r7 = fma(r12, W[6][2], r13)
			r13 = (r9 * W[11][1])
			r12 = (r9 * W[9][1])
			r14 = (r9 * W[8][1])
			r9 = fma(r10, W[7][3], r6)
			r6 = fma(r10, W[6][3], r7)
			r10 = fma(r5, W[11][2], r13)
			r13 = fma(r5, W[9][2], r12)
			r12 = fma(r5, W[8][2], r14)
			r14 = fma(r11, W[7][4], r9)
			r9 = fma(r11, W[6][4], r6)
			r6 = (1.0 / r14)
			r14 = fma(r8, W[11][3], r10)
			r10 = fma(r8, W[9][3], r13)
			r13 = fma(r8, W[8][3], r12)
			r8 = (r14 + W[11][4])
			r14 = (r10 + W[9][4])
			r10 = (r9 * r6)
			r9 = (r13 + W[8][4])
			r13 = (r10 * r8)
			r3 = r9
			r4 = r14
			r1 = r13
			r2 = r8
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

